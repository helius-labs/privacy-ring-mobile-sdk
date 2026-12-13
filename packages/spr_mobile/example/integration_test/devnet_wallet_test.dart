import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:spr_mobile/spr_mobile.dart';
import 'package:zolana_mobile_demo/app_transport.dart';
import 'package:zolana_mobile_demo/demo_assets.dart';
import 'package:zolana_mobile_demo/demo_keys.dart';
import 'package:zolana_mobile_demo/demo_signer.dart';
import 'package:zolana_mobile_demo/merge_sheet.dart';
import 'package:zolana_mobile_demo/test_cluster_rpc.dart';
import 'package:zolana_mobile_demo/spend_checks.dart';
import 'package:zolana_mobile_demo/wallet_screen.dart' show Network;

/// A private send from demo account A to B on devnet, proved by the
/// deployment's attested prover, with the demo's fee paid to its collector as
/// a second private output of the same proof. A is reopened from its exported
/// keys, sends every request through the application's own transport
/// (`package:http`, logged) and the test signs the spend after a blockhash
/// refresh, as an application that signs itself does; B uses the package's
/// default transport. Then the demo token is shielded, sent and unshielded,
/// and B merges its UTXOs. Opt in, since it spends devnet SOL and needs A
/// funded and a Helius key for devnet:
///
/// ```sh
/// flutter test integration_test/devnet_wallet_test.dart -d DEVICE \
///   --dart-define=ZOLANA_E2E=true --dart-define=ZOLANA_API_KEY=...
/// ```
///
/// `--dart-define=ZOLANA_E2E_PROVER_URL=...` proves with another prover than
/// the deployment's.
const _enabled = bool.fromEnvironment('ZOLANA_E2E');
const _apiKey = String.fromEnvironment('ZOLANA_API_KEY');
const _proverUrl = String.fromEnvironment('ZOLANA_E2E_PROVER_URL');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(initSprMobile);

  final config = WalletConfig(
    rpcUrl: Network.devnet.rpcUrl,
    indexerUrl: Network.devnet.indexerUrl,
    proverUrl: _proverUrl.isEmpty ? Network.devnet.proverUrl : _proverUrl,
    proverTeeNetwork: ProverTeeNetwork.devnet,
    maxSpendInputs: 8,
    mints: [for (final asset in demoAssets) ?asset.config],
  );

  final signers = <SprWallet, DemoSigner>{};
  Future<SprWallet> open(DemoAccount account) async {
    final signer = await DemoSigner.fromSeedHex(
      account.seedHex,
      spendChecks: SpendChecks(TestClusterRpc(Network.devnet.rpcUrl)),
    );
    final wallet = await SprWallet.open(signer: signer, config: config);
    signers[wallet] = signer;
    return wallet;
  }

  Future<String> checkedSpend(
    SprWallet wallet, {
    required List<Payment> payments,
    String? mint,
  }) => signers[wallet]!.spend(wallet, payments: payments, mint: mint);

  Future<TransactionLookup> checkFreshLookup(
    SprWallet wallet,
    String signature,
  ) async {
    final transport = AppTransport();
    final cold = await SprWallet.openWithKeys(
      config: config,
      solanaPublicKey: wallet.solanaPublicKey,
      keys: await wallet.exportKeys(),
      transport: transport.send,
    );
    try {
      final clock = Stopwatch()..start();
      final result = await cold.transaction(signature);
      // ignore: avoid_print
      print(
        'cold signature lookup: ${clock.elapsedMilliseconds} ms, ${result.entries.length} rows',
      );
      expect(result.status, TransactionLookupStatus.ready);
      expect(result.blockTime, isNotNull);
      expect(result.fee, greaterThan(BigInt.zero));
      expect(
        result.entries.map((row) => row.blockTime),
        everyElement(result.blockTime),
      );
      expect(
        transport.sent,
        anyElement(endsWith('/getShieldedTransactionsBySignature')),
      );
      expect(
        transport.sent.where(
          (request) => [
            '/getShieldedTransactionsByTags',
            '/getShieldedTransactionsByNullifiers',
            '/getEncryptedUtxosByTags',
          ].any(request.endsWith),
        ),
        isEmpty,
      );
      final expected = (await wallet.activity())
          .where((row) => row.signature == signature)
          .toList();
      expect(result.entries, orderedEquals(expected));
      final overview = await wallet.overview();
      expect(
        overview.activity.where((row) => row.signature == signature),
        orderedEquals(result.entries),
      );
      return result;
    } finally {
      await cold.close();
      transport.close();
    }
  }

  testWidgets('sends privately from A to B', (tester) async {
    expect(
      _apiKey,
      isNotEmpty,
      reason: 'pass --dart-define=ZOLANA_API_KEY=...',
    );
    final lamports = BigInt.from(1000000);
    final signer = await DemoSigner.fromSeedHex(demoAccounts[0].seedHex);
    final signed = await open(demoAccounts[0]);
    final keys = await signed.exportKeys();
    await signed.close();
    final transport = AppTransport();
    addTearDown(transport.close);
    final sender = await SprWallet.openWithKeys(
      config: config,
      solanaPublicKey: demoAccounts[0].publicKey,
      keys: keys,
      transport: transport.send,
    );
    addTearDown(sender.close);
    expect(sender.shieldedAddress, signed.shieldedAddress);
    final recipient = await open(demoAccounts[1]);
    addTearDown(recipient.close);
    final collector = await open(demoFeeCollector);
    addTearDown(collector.close);
    expect(await sender.registrationStatus(), RegistrationStatus.registered);
    expect(await recipient.registrationStatus(), RegistrationStatus.registered);
    expect(await collector.registrationStatus(), RegistrationStatus.registered);

    final fee = demoFee(lamports);
    final senderBefore = await sender.privateBalance();
    final recipientBefore = await recipient.privateBalance();
    final collectorBefore = await collector.privateBalance();
    expect(senderBefore, greaterThanOrEqualTo(lamports + fee));

    final started = DateTime.now();
    // The demo's fee is a second private output in the same proof.
    final payments = [
      Payment.private(recipient: demoAccounts[1].publicKey, amount: lamports),
      Payment.private(recipient: demoFeeCollector.publicKey, amount: fee),
    ];
    final prepared = await sender.prepareSpend(payments: payments);
    expect(
      prepared.operation,
      Operation.spend(payments: payments, createdTokenAccounts: const []),
    );
    final checks = SpendChecks(TestClusterRpc(Network.devnet.rpcUrl));
    final request = SpendRequest(payments: payments);
    await checks.verify(
      message: prepared.message,
      openings: prepared.outputOpenings,
      sender: signer.publicKey,
      request: request,
    );
    // A slow approval: the same proof under a new blockhash.
    final transaction = await sender.refresh(prepared);
    expect(
      transaction.lastValidBlockHeight,
      greaterThanOrEqualTo(prepared.lastValidBlockHeight),
    );
    await checks.verify(
      message: transaction.message,
      openings: transaction.outputOpenings,
      sender: signer.publicKey,
      request: request,
    );
    final signature = await sender.submit(transaction, [
      await signer.signMessage(transaction.message, transaction: transaction),
    ]);
    // ignore: avoid_print
    print(
      'sent $signature in ${DateTime.now().difference(started).inMilliseconds} ms '
      '(proof, verification, signing, confirmation)',
    );

    final lookup = await checkFreshLookup(sender, signature);
    expect(
      lookup.payments.map(
        (output) =>
            (output.recipient, output.mint, output.amount, output.isPublic),
      ),
      unorderedEquals([
        (demoAccounts[1].publicKey, null, lamports, false),
        (demoFeeCollector.publicKey, null, fee, false),
      ]),
    );
    expect(
      lookup.entries.single.recipients,
      unorderedEquals([demoAccounts[1].publicKey, demoFeeCollector.publicKey]),
    );
    await checkFreshLookup(recipient, signature);
    await checkFreshLookup(collector, signature);

    // The transfer returned once the indexer had it, so both balances
    // already read its UTXOs.
    expect(await sender.privateBalance(), senderBefore - lamports - fee);
    expect(await recipient.privateBalance(), recipientBefore + lamports);
    expect(await collector.privateBalance(), collectorBefore + fee);
    // ignore: avoid_print
    print(
      'the sender sent ${transport.sent.length} requests through Dart, '
      'proofs: ${transport.sent.where(_isProof)}',
    );
    expect(transport.sent, contains('POST /'));
    expect(transport.sent, anyElement(endsWith('/getMerkleProofs')));
    expect(
      transport.sent.where((r) => r.startsWith('POST ') && _isProof(r)),
      hasLength(1),
    );
    // The wallet fetches the signed devnet policy and the prover attests
    // before it gets the encrypted request; nothing else is fetched.
    const fetched = {'GET /attestation', 'GET /tee-policy/devnet.json'};
    expect(transport.sent, containsAll(fetched));
    expect(
      transport.sent.where(
        (r) => r.startsWith('GET ') && !_isProof(r) && !fetched.contains(r),
      ),
      isEmpty,
    );
  }, skip: !_enabled);

  testWidgets('shields, sends and unshields the demo token', (tester) async {
    final mint = demoToken.mint!;
    final rpc = TestClusterRpc(Network.devnet.rpcUrl);
    final sender = await open(demoAccounts[0]);
    addTearDown(sender.close);
    final recipient = await open(demoAccounts[1]);
    addTearDown(recipient.close);
    final shield = demoToken.parse('1')!;
    final send = demoToken.parse('0.5')!;
    final unshield = demoToken.parse('0.25')!;
    expect(
      await rpc.tokenBalance(demoAccounts[0].publicKey, mint),
      greaterThanOrEqualTo(shield),
      reason: 'account A holds the demo token',
    );
    final senderBefore = await sender.privateBalance(mint: mint);
    final recipientBefore = await recipient.privateBalance(mint: mint);

    await sender.deposit(shield, mint: mint);
    expect(await sender.privateBalance(mint: mint), senderBefore + shield);

    final sent = await checkedSpend(
      sender,
      payments: [
        Payment.private(recipient: demoAccounts[1].publicKey, amount: send),
      ],
      mint: mint,
    );
    await checkFreshLookup(sender, sent);
    await checkFreshLookup(recipient, sent);
    expect(
      await sender.privateBalance(mint: mint),
      senderBefore + shield - send,
    );
    expect(await recipient.privateBalance(mint: mint), recipientBefore + send);
    final received = (await recipient.activity()).first;
    expect(
      (received.signature, received.kind, received.mint, received.amount),
      (sent, ActivityKind.received, mint, send),
    );

    final publicBefore = await rpc.tokenBalance(
      demoAccounts[1].publicKey,
      mint,
    );
    final withdrawn = await checkedSpend(
      recipient,
      payments: [
        Payment.public(recipient: demoAccounts[1].publicKey, amount: unshield),
      ],
      mint: mint,
    );
    await checkFreshLookup(recipient, withdrawn);
    expect(
      await rpc.tokenBalance(demoAccounts[1].publicKey, mint),
      publicBefore + unshield,
    );
    expect(
      await recipient.privateBalance(mint: mint),
      recipientBefore + send - unshield,
    );
  }, skip: !_enabled);

  testWidgets('merges B UTXOs from the merge sheet', (tester) async {
    final transport = AppTransport();
    addTearDown(transport.close);
    final wallet = await SprWallet.open(
      signer: await DemoSigner.fromSeedHex(demoAccounts[1].seedHex),
      config: config,
      transport: transport.send,
    );
    addTearDown(wallet.close);
    await wallet.setMerging(false);
    // Enough UTXOs even when an earlier test already merged.
    for (var i = 0; i < 2; i++) {
      await wallet.deposit(BigInt.from(1000000));
    }
    final before = await wallet.privateBalance();
    final balance = (await wallet.balances()).firstWhere((b) => b.mint == null);
    final started = DateTime.now();
    late String signature;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MergeSheet(
            asset: sol,
            utxos: balance.utxos,
            readEnabled: wallet.mergingEnabled,
            setEnabled: (enabled) => wallet.setMerging(enabled),
            merge: () async => signature = await wallet.merge(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(await wallet.mergingEnabled(), isTrue);
    await tester.tap(find.widgetWithText(FilledButton, 'Merge with TEE'));
    await tester.pumpAndSettle();
    expect(
      find.text('Utxos merged. Your private balance is unchanged.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(await wallet.mergingEnabled(), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await checkFreshLookup(wallet, signature);
    // ignore: avoid_print
    print(
      'merged in ${DateTime.now().difference(started).inMilliseconds} ms: '
      '$signature',
    );
    expect(await wallet.privateBalance(), before);
    final newest = (await wallet.activity()).first;
    expect(
      (newest.signature, newest.kind),
      (signature, ActivityKind.selfTransfer),
    );
    expect(
      transport.sent.where((r) => r.startsWith('POST ') && _isProof(r)),
      hasLength(1),
    );
    expect(transport.sent, contains('GET /attestation'));
  }, skip: !_enabled);
}

/// A proof request or status poll: `/prove/<key>` on a prover, the key-less
/// `/prove` on the Helius gateway.
bool _isProof(String request) =>
    RegExp(r'/prove(/|$)').hasMatch(request.split(' ').last);
