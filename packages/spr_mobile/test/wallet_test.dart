import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_rust_bridge/flutter_rust_bridge.dart' as frb;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:spr_mobile/src/http_transport.dart';
import 'package:spr_mobile/src/rust/third_party/spr_mobile.dart'
    show TransportOutcome, TransportOutcome_Failure, TransportOutcome_Response;
import 'package:spr_mobile/src/rust/third_party/spr_wallet.dart'
    show Wallet, PreparedTransaction, TransportFailure;
import 'package:spr_mobile/spr_mobile.dart';

const owner = 'Owner1111111111111111111111111111111111111';
const config = WalletConfig(
  rpcUrl: 'https://rpc.example',
  indexerUrl: 'https://indexer.example',
  proverUrl: 'https://prover.example',
);

final savedKeys = WalletKeys(
  viewingPrivateKey: Uint8List.fromList([1]),
  viewingPublicKey: Uint8List.fromList([2]),
  nullifierPrivateKey: Uint8List.fromList([3]),
  nullifierPublicKey: Uint8List.fromList([4]),
);

TransportResponse response(TransportOutcome outcome) =>
    (outcome as TransportOutcome_Response).field0;

TransportFailure failure(TransportOutcome outcome) =>
    (outcome as TransportOutcome_Failure).field0;

/// Declines every transaction; opening only needs the derivation message.
class DecliningSigner extends RecordingSigner {
  @override
  Future<Uint8List> signMessage(
    Uint8List message, {
    PreparedTransaction? transaction,
  }) async {
    if (requests.isNotEmpty) throw StateError('declined');
    return super.signMessage(message, transaction: transaction);
  }
}

class RecordingSigner implements SolanaSigner {
  final requests = <(Uint8List, PreparedTransaction?)>[];

  /// What the signer does before it signs, as an approval sheet reads the
  /// wallet.
  Future<void> Function()? whenAsked;

  @override
  String get publicKey => owner;

  @override
  Future<Uint8List> signMessage(
    Uint8List message, {
    PreparedTransaction? transaction,
  }) async {
    requests.add((message, transaction));
    await whenAsked?.call();
    return Uint8List.fromList([...message.reversed]);
  }
}

class FakePending implements PreparedTransaction {
  @override
  CachedOutput? get cachedOutput => null;
  FakePending(
    this.message, {
    this.signers = const [owner],
    this.height = 100,
    this.operation = const Operation.registration(),
    this.outputOpenings = const [],
    BigInt? priorityFeeLamports,
  }) : priorityFeeLamports = priorityFeeLamports ?? BigInt.zero;

  @override
  final Uint8List message;
  @override
  final List<String> signers;
  final int height;
  @override
  final Operation operation;
  @override
  final BigInt priorityFeeLamports;

  @override
  final List<OutputOpening> outputOpenings;

  @override
  BigInt get lastValidBlockHeight => BigInt.from(height);

  @override
  String get feePayer => signers.first;

  @override
  void dispose() {}

  @override
  bool get isDisposed => false;
}

class FakeCachedOutput implements CachedOutput {
  @override
  bool isDisposed = false;

  @override
  void dispose() => isDisposed = true;

  @override
  CachedOutput copy() {
    if (isDisposed) throw StateError('cached output was consumed');
    return FakeCachedOutput();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeWallet implements Wallet {
  CacheTarget? cachedTarget;
  MergeInputs? mergeInputs;
  List<SpendableUtxo> utxos = [];
  @override
  Future<List<SpendableUtxo>> spendableUtxos() async => utxos;
  List<CachedOutput>? cachedSpendInputs;
  bool cacheReady = true;
  @override
  Future<PreparedTransaction> prepareCachedMerge({
    required CacheTarget target,
    required MergeInputs inputs,
    BigInt? priorityFeeLamports,
  }) async {
    cachedTarget = target;
    mergeInputs = inputs;
    return prepareMerge(
      feePayer: target.sponsor,
      priorityFeeLamports: priorityFeeLamports,
    );
  }

  @override
  Future<PreparedTransaction> prepareCachedSpend({
    required List<Payment> payments,
    required List<CachedOutput> cachedInputs,
    String? mint,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) async {
    cachedSpendInputs = cachedInputs;
    for (final input in cachedInputs) {
      input.dispose(); // The bridge takes ownership, including on failures.
    }
    return prepareSpend(
      payments: payments,
      mint: mint,
      feePayer: feePayer,
      priorityFeeLamports: priorityFeeLamports,
    );
  }

  @override
  Future<void> verifyCachedOutputs({
    required List<CachedOutput> outputs,
  }) async {
    for (final output in outputs) {
      output.dispose();
    }
    if (!cacheReady) throw const WalletError.client(message: 'cache not ready');
  }

  @override
  Future<String> exportPreparedTransaction({
    required PreparedTransaction pending,
  }) async => 'snapshot';
  @override
  Future<PreparedTransaction> restorePreparedTransaction({
    required String snapshot,
  }) async => FakePending(Uint8List(1));

  final submitted = <(PreparedTransaction, List<Uint8List>)>[];
  final released = <PreparedTransaction>[];
  final waited = <(String, BigInt?)>[];
  final confirmed = <(PreparedTransaction, String)>[];
  final events = <String>[];
  Completer<void>? holdBalances;

  /// What balances() fails with once it is let go, as a native read whose
  /// request failed does.
  WalletError? balancesError;
  Completer<void>? holdSpend;
  Completer<void>? holdRegistration;
  Completer<void>? holdSubmit;
  Object? spendError;
  WalletError? submitError;
  Object? shieldedAddressError;
  Object? disposeError;
  bool disposed = false;
  List<String> spendSigners = const [owner];
  String? spendFeePayer;

  /// The priority fee each prepare call was given, in call order.
  final priorityFees = <BigInt?>[];

  @override
  Future<String> shieldedAddress() async {
    if (shieldedAddressError case final error?) throw error;
    return 'shielded';
  }

  @override
  Future<WalletKeys> exportKeys() async => savedKeys;

  @override
  Future<void> release({required PreparedTransaction pending}) async =>
      released.add(pending);

  @override
  Future<void> waitForTransaction({
    required String signature,
    BigInt? lastValidBlockHeight,
  }) async => waited.add((signature, lastValidBlockHeight));

  /// A new blockhash: new message bytes and a later height, same signers.
  @override
  Future<PreparedTransaction> refresh({
    required PreparedTransaction pending,
  }) async {
    final old = pending as FakePending;
    return FakePending(
      Uint8List.fromList([...old.message, 0]),
      signers: old.signers,
      height: old.height + 150,
      operation: old.operation,
    );
  }

  RegistrationStatus status = RegistrationStatus.registered;

  @override
  Future<RegistrationStatus> registrationStatus() async => status;

  @override
  Future<List<TokenBalance>> balances() async {
    events.add('balances start');
    await holdBalances?.future;
    events.add('balances end');
    final error = balancesError;
    if (error != null) throw error;
    return const [];
  }

  @override
  Future<BigInt> privateBalance({String? mint}) async => BigInt.two;

  @override
  Future<List<ActivityEntry>> activity() async => const [];

  final lookups = <String>[];
  final lookupOpenings = <List<OutputOpening>>[];
  TransactionLookup lookup = TransactionLookup(
    status: TransactionLookupStatus.ready,
    entries: const [],
    payments: const [],
    indexedSlot: BigInt.zero,
  );
  WalletError? lookupError;
  @override
  Future<TransactionLookup> transaction({
    required String signature,
    required List<OutputOpening> openings,
  }) async {
    lookups.add(signature);
    lookupOpenings.add(openings);
    if (lookupError case final error?) throw error;
    return lookup;
  }

  final registrationMerging = <bool?>[];
  final registrationFeePayers = <String?>[];

  @override
  Future<PreparedTransaction?> prepareRegistration({
    bool? enableMerging,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) async {
    registrationMerging.add(enableMerging);
    registrationFeePayers.add(feePayer);
    priorityFees.add(priorityFeeLamports);
    await holdRegistration?.future;
    return switch (status) {
      RegistrationStatus.registered => null,
      RegistrationStatus.conflict =>
        throw const WalletError.registrationConflict(owner: owner),
      RegistrationStatus.notRegistered => FakePending(Uint8List.fromList([3])),
    };
  }

  bool merging = false;
  final merges = <(String?, int?, String?)>[];

  @override
  Future<bool> mergingEnabled() async => merging;

  @override
  Future<PreparedTransaction?> prepareMerging({
    required bool enabled,
    BigInt? priorityFeeLamports,
  }) async {
    priorityFees.add(priorityFeeLamports);
    return enabled == merging
        ? null
        : FakePending(
            Uint8List.fromList([5]),
            operation: Operation.merging(enabled: enabled),
          );
  }

  @override
  Future<PreparedTransaction> prepareMerge({
    String? mint,
    int? maxInputs,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) async {
    priorityFees.add(priorityFeeLamports);
    if (!merging) throw const WalletError.mergingDisabled();
    merges.add((mint, maxInputs, feePayer));
    return FakePending(
      Uint8List.fromList([6]),
      operation: Operation.merge(mint: mint, amount: BigInt.two),
    );
  }

  @override
  Future<PreparedTransaction> prepareDeposit({
    String? mint,
    required BigInt amount,
    BigInt? priorityFeeLamports,
  }) async {
    priorityFees.add(priorityFeeLamports);
    return FakePending(
      Uint8List.fromList([1, 2]),
      operation: Operation.deposit(
        mint: mint,
        amount: amount,
        createsSplInterface: false,
      ),
      priorityFeeLamports: priorityFeeLamports,
    );
  }

  @override
  Future<PreparedTransaction> prepareSpend({
    required List<Payment> payments,
    String? mint,
    String? feePayer,
    BigInt? priorityFeeLamports,
  }) async {
    priorityFees.add(priorityFeeLamports);
    events.add('spend ${mint ?? 'SOL'}');
    spendFeePayer = feePayer;
    await holdSpend?.future;
    final error = spendError;
    if (error != null) throw error;
    return FakePending(
      Uint8List.fromList([7, 8]),
      signers: spendSigners,
      operation: Operation.spend(
        mint: mint,
        payments: payments,
        createdTokenAccounts: const [],
      ),
    );
  }

  @override
  Future<String> submit({
    required PreparedTransaction pending,
    required List<Uint8List> signatures,
  }) async {
    submitted.add((pending, signatures));
    await holdSubmit?.future;
    if (submitError case final error?) throw error;
    return 'signature';
  }

  @override
  Future<void> confirm({
    required PreparedTransaction pending,
    required String signature,
  }) async {
    confirmed.add((pending, signature));
  }

  @override
  void dispose() {
    events.add('dispose');
    disposed = true;
    if (disposeError case final error?) throw error;
  }

  @override
  bool get isDisposed => disposed;

  @override
  Future<WalletOverview> overview() async {
    events.add('overview');
    return WalletOverview(
      balances: const [],
      activity: const [],
      unresolvedAssets: UnresolvedAssets(
        assetIds: frb.Uint64List(0),
        mints: const [],
      ),
    );
  }
}

class FakeBackend implements WalletBackend {
  FakeBackend(this.wallet);

  final FakeWallet wallet;
  WalletConfig? config;
  Uint8List? openedWith;
  WalletKeys? openedWithKeys;
  NativeTransport? transport;

  @override
  Future<Uint8List> derivationMessage(String solanaPubkey) async =>
      Uint8List.fromList(solanaPubkey.codeUnits);

  @override
  Future<Wallet> open(
    WalletConfig config,
    String solanaPubkey,
    Uint8List derivationSignature,
    NativeTransport transport,
  ) async {
    this.config = config;
    openedWith = derivationSignature;
    this.transport = transport;
    return wallet;
  }

  @override
  Future<Wallet> openWithKeys(
    WalletConfig config,
    String solanaPubkey,
    WalletKeys keys,
    NativeTransport transport,
  ) async {
    this.config = config;
    openedWithKeys = keys;
    this.transport = transport;
    return wallet;
  }
}

Future<(SprWallet, FakeWallet, RecordingSigner, FakeBackend)>
openWallet() async {
  final native = FakeWallet();
  final backend = FakeBackend(native);
  final signer = RecordingSigner();
  final wallet = await SprWallet.open(
    config: config,
    signer: signer,
    backend: backend,
  );
  return (wallet, native, signer, backend);
}

Matcher throwsWalletError(WalletError error) => throwsA(error);

void main() {
  test('activity rows compare recipient lists by value across reads', () {
    ActivityEntry row({List<String>? recipients}) => ActivityEntry(
      kind: ActivityKind.sent,
      amount: BigInt.from(20),
      signature: 'signature',
      slot: BigInt.from(10),
      blockTime: 1800000000,
      index: BigInt.one,
      recipients: recipients ?? [],
    );
    final first = row(recipients: ['recipient']);
    final second = row(recipients: ['recipient']);
    expect(first, second);
    expect(first.hashCode, second.hashCode);
    expect(row(recipients: ['other']), isNot(first));
    expect(row(), row());
  });

  test('transaction lookups compare rows and outputs by value', () {
    TransactionLookup lookup() => TransactionLookup(
      status: TransactionLookupStatus.ready,
      entries: [
        ActivityEntry(
          kind: ActivityKind.sent,
          amount: BigInt.from(20),
          signature: 'signature',
          slot: BigInt.from(10),
          index: BigInt.one,
          recipients: ['recipient'],
        ),
      ],
      payments: [
        TransactionPayment(
          recipient: 'recipient',
          amount: BigInt.from(20),
          isPublic: false,
        ),
      ],
      fee: BigInt.from(5000),
      indexedSlot: BigInt.from(90),
    );
    expect(lookup(), lookup());
    expect(lookup().hashCode, lookup().hashCode);
    expect(lookup().copyWith(payments: const []), isNot(lookup()));
  });

  test(
    'signature lookup preserves rows, outputs, metadata and statuses',
    () async {
      final (wallet, native, _, _) = await openWallet();
      for (final status in TransactionLookupStatus.values) {
        native.lookup = TransactionLookup(
          status: status,
          entries: const [],
          payments: status == TransactionLookupStatus.ready
              ? [
                  TransactionPayment(
                    recipient: 'recipient',
                    amount: BigInt.from(20),
                    isPublic: false,
                  ),
                  TransactionPayment(
                    recipient: 'withdrawal',
                    amount: BigInt.from(30),
                    isPublic: true,
                  ),
                ]
              : const [],
          blockTime: 1800000000,
          fee: BigInt.from(5000),
          indexedSlot: BigInt.from(90),
          slot: BigInt.from(100),
        );
        expect(await wallet.transaction('signature'), same(native.lookup));
      }
      expect(
        native.lookups,
        List.filled(TransactionLookupStatus.values.length, 'signature'),
      );
      expect(native.lookupOpenings, everyElement(isEmpty));
      final opening = OutputOpening(
        amount: BigInt.one,
        blinding: Uint8List(31),
        treeId: 0,
        compact: false,
      );
      final prepared = FakePending(
        Uint8List.fromList([1, 2, 3]),
        outputOpenings: [opening],
      );
      expect(
        await wallet.transaction('signature', prepared: prepared),
        same(native.lookup),
      );
      expect(native.lookupOpenings.last, [opening]);
      native.lookupError = const WalletError.client(message: 'unavailable');
      await expectLater(
        wallet.transaction('signature'),
        throwsWalletError(native.lookupError!),
      );
      await wallet.close();
      await expectLater(
        wallet.transaction('signature'),
        throwsWalletError(const WalletError.walletClosed()),
      );
    },
  );

  test('opens from a signature over the derivation message', () async {
    final (wallet, _, signer, backend) = await openWallet();

    expect(wallet.shieldedAddress, 'shielded');
    expect(signer.requests.single.$1, Uint8List.fromList(owner.codeUnits));
    expect(signer.requests.single.$2, isNull);
    expect(
      backend.openedWith,
      Uint8List.fromList(owner.codeUnits.reversed.toList()),
    );
  });

  test('hands the application transport to the native wallet', () async {
    final requests = <TransportRequest>[];
    Future<TransportResponse> transport(TransportRequest request) async {
      requests.add(request);
      return TransportResponse(
        status: 200,
        headers: const {},
        body: Uint8List.fromList([7]),
      );
    }

    final request = TransportRequest(
      method: 'POST',
      url: 'https://rpc.example',
      headers: const {'x-token': 'token'},
      body: Uint8List.fromList([1]),
      timeoutMs: 29000,
    );
    final opened = FakeBackend(FakeWallet());
    await SprWallet.open(
      config: config,
      signer: RecordingSigner(),
      transport: transport,
      backend: opened,
    );
    final outcome = await opened.transport!(request);
    expect(response(outcome).status, 200);
    expect(response(outcome).body, [7]);

    final reopened = FakeBackend(FakeWallet());
    await SprWallet.openWithKeys(
      config: config,
      solanaPublicKey: owner,
      keys: savedKeys,
      transport: transport,
      backend: reopened,
    );
    await reopened.transport!(request);
    expect(requests, [request, request]);
  });

  test('hands the wallet a transport failure as its message only', () async {
    final request = TransportRequest(
      method: 'POST',
      url: 'https://rpc.example/?api-key=secret',
      headers: const {},
      body: Uint8List(0),
      timeoutMs: 29000,
    );
    Future<TransportOutcome> failing(Object error) async {
      final backend = FakeBackend(FakeWallet());
      await SprWallet.open(
        config: config,
        signer: RecordingSigner(),
        transport: (_) async => throw error,
        backend: backend,
      );
      return backend.transport!(request);
    }

    final failed = failure(await failing(StateError('no network')));
    // No stack trace: the message is all the wallet gets.
    expect(failed.message, 'Bad state: no network');
    expect(failed.status, isNull);
    expect(failure(await failing(_Unprintable())).message, 'transport error');

    // The status arrived: the wallet does not send the request again.
    final lost = failure(
      await failing(
        const TransportResponseLost(200, 'Connection reset by peer'),
      ),
    );
    expect(lost.message, 'Connection reset by peer');
    expect(lost.status, 200);
  });

  test(
    'hands the default transport to the native wallet without one',
    () async {
      final (wallet, _, _, backend) = await openWallet();
      final transport = backend.transport!;

      // Closing the wallet closes its connection pool: the request fails
      // before any connection, as a message.
      await wallet.close();
      final outcome = await transport(
        TransportRequest(
          method: 'POST',
          url: 'https://rpc.example',
          headers: const {},
          body: Uint8List(0),
          timeoutMs: 29000,
        ),
      );
      expect(failure(outcome).message, contains('closed'));
    },
  );

  test('refuses plaintext URLs at open with the default transport', () async {
    Future<FakeBackend> open(
      WalletConfig config, {
      bool allowInsecureHttp = false,
      SprTransport? transport,
      RecordingSigner? signer,
    }) async {
      final backend = FakeBackend(FakeWallet());
      await SprWallet.open(
        config: config,
        signer: signer ?? RecordingSigner(),
        transport: transport,
        allowInsecureHttp: allowInsecureHttp,
        backend: backend,
      );
      return backend;
    }

    WalletConfig withUrls({String? rpc, String? indexer, String? prover}) =>
        WalletConfig(
          rpcUrl: rpc ?? config.rpcUrl,
          indexerUrl: indexer ?? config.indexerUrl,
          proverUrl: prover ?? config.proverUrl,
        );
    const plaintext = 'http://10.0.2.2:8899/?api-key=secret';
    // The error names the field, and the URL without its key.
    const reported = 'http://10.0.2.2:8899/?api-key=redacted';
    Matcher refuses(String field) => throwsA(
      isA<ArgumentError>()
          .having((e) => e.name, 'name', field)
          .having((e) => e.invalidValue, 'invalidValue', reported),
    );
    for (final (insecure, error) in [
      (withUrls(rpc: plaintext), refuses('rpcUrl')),
      (withUrls(indexer: plaintext), refuses('indexerUrl')),
      (withUrls(prover: plaintext), refuses('proverUrl')),
    ]) {
      final signer = RecordingSigner();
      await expectLater(open(insecure, signer: signer), error);
      // Before the signer is asked or the native wallet opens.
      expect(signer.requests, isEmpty);
      await open(insecure, allowInsecureHttp: true);
      // An application transport applies its own policy.
      await open(
        insecure,
        transport: (_) async => TransportResponse(
          status: 200,
          headers: const {},
          body: Uint8List(0),
        ),
      );
    }
    await expectLater(
      SprWallet.openWithKeys(
        config: withUrls(indexer: plaintext),
        solanaPublicKey: owner,
        keys: savedKeys,
        backend: FakeBackend(FakeWallet()),
      ),
      refuses('indexerUrl'),
    );
    await open(
      withUrls(
        rpc: 'http://localhost:8899',
        indexer: 'http://127.0.0.1:8784/v1/spr',
        prover: 'http://[::1]:3001',
      ),
    );
  });

  test('hands the prover and its network to the native wallet', () async {
    const remote = WalletConfig(
      rpcUrl: 'https://rpc.example',
      indexerUrl: 'https://indexer.example',
      proverUrl: 'https://backend.example/spr?api-key=secret',
      proverTeeNetwork: ProverTeeNetwork.devnet,
    );
    final opened = FakeBackend(FakeWallet());
    await SprWallet.open(
      config: remote,
      signer: RecordingSigner(),
      backend: opened,
    );
    final reopened = FakeBackend(FakeWallet());
    await SprWallet.openWithKeys(
      config: remote,
      solanaPublicKey: owner,
      keys: savedKeys,
      backend: reopened,
    );
    for (final backend in [opened, reopened]) {
      expect(backend.config, remote);
    }
  });

  test('a failed open releases the native wallet and its transport', () async {
    final native = FakeWallet()..shieldedAddressError = StateError('bridge');
    final backend = FakeBackend(native);
    await expectLater(
      SprWallet.open(
        config: config,
        signer: RecordingSigner(),
        backend: backend,
      ),
      throwsStateError,
    );
    expect(native.disposed, isTrue);
    final outcome = await backend.transport!(
      TransportRequest(
        method: 'GET',
        url: 'https://prover.example/policy',
        headers: const {},
        body: Uint8List(0),
        timeoutMs: 29000,
      ),
    );
    expect(failure(outcome).message, contains('closed'));
  });

  test('close aborts a request in flight instead of waiting for it', () async {
    // A server that takes the request and never answers.
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((_) {});
    final (wallet, native, _, backend) = await openWallet();
    // The running native step waits for its request, as an indexer read does.
    final request = backend.transport!(
      TransportRequest(
        method: 'POST',
        url: 'http://127.0.0.1:${server.port}/v1/spr',
        headers: const {},
        body: Uint8List(0),
        timeoutMs: 29000,
      ),
    );
    native
      ..holdBalances = Completer()
      ..balancesError = const WalletError.client(
        message: 'transport failed: connection closed',
      );
    unawaited(request.whenComplete(native.holdBalances!.complete));
    final running = wallet.balances();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final clock = Stopwatch()..start();
    await wallet.close();
    expect(clock.elapsed, lessThan(const Duration(seconds: 5)));
    expect(await request, isA<TransportOutcome_Failure>());
    await expectLater(
      running,
      throwsWalletError(const WalletError.walletClosed()),
    );
  });

  test('close releases the default transport when dispose fails', () async {
    final (wallet, native, _, backend) = await openWallet();
    native.disposeError = StateError('dispose');
    await expectLater(wallet.close(), throwsStateError);
    final outcome = await backend.transport!(
      TransportRequest(
        method: 'GET',
        url: 'https://prover.example/policy',
        headers: const {},
        body: Uint8List(0),
        timeoutMs: 29000,
      ),
    );
    expect(failure(outcome).message, contains('closed'));
  });

  group('HttpTransport', () {
    final request = TransportRequest(
      method: 'POST',
      url: 'https://rpc.example/?api-key=secret',
      headers: const {'content-type': 'application/json'},
      body: Uint8List.fromList([1, 2]),
      timeoutMs: 29000,
    );

    test('sends the request as it is and returns any status', () async {
      http.Request? sent;
      final transport = HttpTransport(
        client: MockClient((request) async {
          sent = request;
          return http.Response.bytes([9], 401);
        }),
      );
      final response = await transport.send(request);
      expect(response.status, 401);
      expect(response.body, [9]);
      expect(sent!.method, 'POST');
      expect(sent!.url.toString(), request.url);
      expect(sent!.headers, request.headers);
      expect(sent!.bodyBytes, [1, 2]);
      expect(sent!.followRedirects, isTrue);
    });

    test('stops reading a body past maxResponseBytes', () async {
      TransportRequest key(int? max) => TransportRequest(
        method: 'GET',
        url: 'https://prover.example/policy',
        headers: const {},
        body: Uint8List(0),
        maxResponseBytes: max,
        timeoutMs: 29000,
      );
      final declared = HttpTransport(
        client: MockClient(
          (_) async => http.Response.bytes([1, 2, 3, 4, 5], 200),
        ),
      );
      // Without a content length, it counts what arrives.
      final chunks = <List<int>>[];
      final streamed = HttpTransport(
        client: MockClient.streaming(
          (_, _) async => http.StreamedResponse(
            Stream.fromIterable([
              [1, 2, 3],
              [4, 5],
            ]).map((chunk) {
              chunks.add(chunk);
              return chunk;
            }),
            200,
          ),
        ),
      );
      for (final transport in [declared, streamed]) {
        expect((await transport.send(key(5))).body, [1, 2, 3, 4, 5]);
        expect((await transport.send(key(null))).body, hasLength(5));
        await expectLater(
          transport.send(key(4)),
          throwsA(
            isA<Exception>().having(
              (e) => '$e',
              'message',
              'response body exceeds 4 bytes',
            ),
          ),
        );
      }
      expect(chunks, hasLength(6));
    });

    test(
      'reports a body lost after the status, not a body too large',
      () async {
        TransportRequest get(int? max) => TransportRequest(
          method: 'GET',
          url: 'https://prover.example/prove/k/status',
          headers: const {},
          body: Uint8List(0),
          maxResponseBytes: max,
          timeoutMs: 29000,
        );
        Stream<List<int>> resetAfterTwoBytes() async* {
          yield [1, 2];
          throw http.ClientException('Connection reset');
        }

        final reset = HttpTransport(
          client: MockClient.streaming(
            (_, _) async => http.StreamedResponse(resetAfterTwoBytes(), 200),
          ),
        );
        await expectLater(
          reset.send(get(null)),
          throwsA(
            isA<TransportResponseLost>()
                .having((e) => e.status, 'status', 200)
                .having(
                  (e) => '${e.cause}',
                  'cause',
                  contains('Connection reset'),
                ),
          ),
        );
        await expectLater(
          reset.send(get(1)),
          throwsA(isNot(isA<TransportResponseLost>())),
        );
      },
    );

    Stream<List<int>> slowly() async* {
      for (final byte in [1, 2, 3]) {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        yield [byte];
      }
    }

    TransportRequest within(int timeoutMs) => TransportRequest(
      method: 'POST',
      url: 'https://prover.example/prove/k',
      headers: const {},
      body: Uint8List(0),
      timeoutMs: timeoutMs,
    );

    test('bounds a request by its timeoutMs', () async {
      final slow = HttpTransport(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return http.Response('', 200);
        }),
      );
      await expectLater(
        slow.send(within(20)),
        throwsA(isA<TimeoutException>()),
      );
    test('a request past its timeoutMs is dropped', () async {
      // A server that takes the request and never answers.
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      final dropped = Completer<void>();
      void drop([Object? _]) {
        if (!dropped.isCompleted) dropped.complete();
      }

      server.listen(
        (socket) => socket.listen((_) {}, onDone: drop, onError: drop),
      );
      final transport = HttpTransport();
      addTearDown(transport.close);
      final unanswered = TransportRequest(
        method: 'POST',
        url: 'http://127.0.0.1:${server.port}/',
        headers: const {},
        body: Uint8List(0),
        timeoutMs: 100,
      );
      await expectLater(
        transport.send(unanswered),
        throwsA(isA<TimeoutException>()),
      );
      await dropped.future.timeout(const Duration(seconds: 2));
    });

      expect((await slow.send(within(2000))).status, 200);
    });

    // The SDK gives up at its own deadline and would send the proof request
    // again; the transport reports first that the status arrived.
    test('timeoutMs bounds the whole body, keeping its status', () async {
      final dripping = HttpTransport(
        client: MockClient.streaming(
          (_, _) async => http.StreamedResponse(slowly(), 200),
        ),
      );
      final started = DateTime.now();
      await expectLater(
        dripping.send(within(100)),
        throwsA(
          isA<TransportResponseLost>()
              .having((e) => e.status, 'status', 200)
              .having((e) => e.cause, 'cause', isA<TimeoutException>()),
        ),
      );
      expect(DateTime.now().difference(started).inMilliseconds, lessThan(170));
      expect((await dripping.send(within(1000))).body, [1, 2, 3]);
    });

    test('isSecureUrl allows https and http to this device only', () {
      for (final url in [
        'https://keys.example/k.key',
        'http://localhost:8899/',
        'http://127.0.0.1:8784/v1/spr',
        'http://[::1]:1/',
      ]) {
        expect(isSecureUrl(url), isTrue, reason: url);
      }
      for (final url in [
        'http://10.0.2.2:8784/v1/spr',
        'http://localhost.evil.com/',
        'ftp://keys.example/',
        '::not a url',
      ]) {
        expect(isSecureUrl(url), isFalse, reason: url);
      }
    });
  });

  test('opens from saved keys without asking for a signature', () async {
    final native = FakeWallet();
    final backend = FakeBackend(native);
    final wallet = await SprWallet.openWithKeys(
      config: config,
      solanaPublicKey: owner,
      keys: savedKeys,
      backend: backend,
    );

    expect(backend.openedWithKeys, savedKeys);
    expect(wallet.solanaPublicKey, owner);
    expect(wallet.shieldedAddress, 'shielded');
    expect(await wallet.exportKeys(), savedKeys);
    // Without a signer the application signs the prepared transactions.
    final prepared = await wallet.prepareSpend(
      payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
    );
    expect(prepared.signers, [owner]);
    await expectLater(
      wallet.spend(
        payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
      ),
      throwsStateError,
    );
    expect(native.submitted, isEmpty);
    expect(native.events, ['spend SOL'], reason: 'nothing was proved for it');
  });

  test('signs with the signer passed with the saved keys', () async {
    final native = FakeWallet();
    final signer = RecordingSigner();
    final wallet = await SprWallet.openWithKeys(
      config: config,
      solanaPublicKey: owner,
      keys: savedKeys,
      signer: signer,
      backend: FakeBackend(native),
    );

    expect(await wallet.deposit(BigInt.one), 'signature');
    expect(
      signer.requests.single.$2?.operation,
      Operation.deposit(amount: BigInt.one, createsSplInterface: false),
    );
    await expectLater(
      SprWallet.openWithKeys(
        config: config,
        solanaPublicKey: 'Other',
        keys: savedKeys,
        signer: signer,
        backend: FakeBackend(FakeWallet()),
      ),
      throwsArgumentError,
    );
  });

  test('releases the UTXOs of a spend that is never sent', () async {
    final native = FakeWallet();
    final wallet = await SprWallet.open(
      config: config,
      signer: DecliningSigner(),
      backend: FakeBackend(native),
    );

    await expectLater(
      wallet.spend(
        payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
      ),
      throwsA(isA<StateError>()),
    );
    expect((native.released.single as FakePending).message, [7, 8]);
    expect(native.submitted, isEmpty);

    final prepared = await wallet.prepareSpend(
      payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
    );
    await wallet.release(prepared);
    expect(native.released, hasLength(2));
    await wallet.waitForTransaction('signature');
    await wallet.waitForTransaction(
      'expiring',
      lastValidBlockHeight: BigInt.from(100),
    );
    expect(native.waited, [
      ('signature', null),
      ('expiring', BigInt.from(100)),
    ]);
  });

  test('refreshes the blockhash of a prepared transaction', () async {
    final (wallet, native, _, _) = await openWallet();
    final prepared = await wallet.prepareSpend(
      payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
    );
    expect(prepared.lastValidBlockHeight, BigInt.from(100));

    final refreshed = await wallet.refresh(prepared);
    expect(refreshed.lastValidBlockHeight, BigInt.from(250));
    expect(refreshed.message, isNot(prepared.message));
    expect(refreshed.signers, prepared.signers);
    expect(
      (refreshed.operation, refreshed.feePayer),
      (prepared.operation, prepared.feePayer),
    );

    await wallet.submit(refreshed, [Uint8List(64)]);
    expect(
      (native.submitted.single.$1 as FakePending).message,
      refreshed.message,
    );
    await wallet.close();
    await expectLater(
      wallet.refresh(prepared),
      throwsWalletError(const WalletError.walletClosed()),
    );
  });

  test('signs the proved message with its facts and submits it', () async {
    final (wallet, native, signer, _) = await openWallet();

    final signature = await wallet.spend(
      payments: [
        Payment.private(recipient: 'Recipient', amount: BigInt.from(5)),
      ],
    );

    expect(signature, 'signature');
    expect(signer.requests.last.$1, [7, 8]);
    expect(
      signer.requests.last.$2?.operation,
      Operation.spend(
        payments: [
          Payment.private(recipient: 'Recipient', amount: BigInt.from(5)),
        ],
        createdTokenAccounts: const [],
      ),
    );
    expect(native.submitted.single.$2.single, [8, 7]);
  });

  test('prepares for an application that signs and sends itself', () async {
    final (wallet, native, signer, _) = await openWallet();

    final transaction = await wallet.prepareSpend(
      payments: [
        Payment.private(recipient: 'Recipient', amount: BigInt.from(5)),
      ],
      mint: 'Mint',
    );
    expect(native.events, ['spend Mint']);
    expect(transaction.message, [7, 8]);
    expect(transaction.signers, [owner]);
    expect(
      (transaction.operation, transaction.feePayer),
      (
        Operation.spend(
          mint: 'Mint',
          payments: [
            Payment.private(recipient: 'Recipient', amount: BigInt.from(5)),
          ],
          createdTokenAccounts: const [],
        ),
        owner,
      ),
    );

    await wallet.confirm(transaction, 'sent-by-the-app');
    expect(native.confirmed.single.$2, 'sent-by-the-app');
    expect(native.submitted, isEmpty);

    final signature = Uint8List.fromList([1]);
    expect(await wallet.submit(transaction, [signature]), 'signature');
    expect(native.submitted.single.$2.single, signature);
    expect(signer.requests, hasLength(1), reason: 'only the open was signed');
  });

  test(
    'cached merges use the sponsor and cached payments take their inputs',
    () async {
      final (wallet, native, _, _) = await openWallet();
      native.merging = true;
      final target = CacheTarget(
        sponsor: 'Sponsor',
        nonce: BigInt.one,
        treeId: 0,
        expiresAt: 2000000000,
        slot: 0,
        maxPriorityFeeLamports: BigInt.from(5000),
        computeUnitLimit: 400000,
      );
      await wallet.prepareCachedMerge(
        target: target,
        inputs: const MergeInputs.smallest(),
      );
      expect(native.cachedTarget, target);
      await wallet.prepareCachedSpend(
        payments: [Payment.public(recipient: owner, amount: BigInt.one)],
        cachedInputs: const [],
      );
      expect(native.cachedSpendInputs, isEmpty);
      final restored = await wallet.restorePreparedTransaction('snapshot');
      expect(await wallet.exportPreparedTransaction(restored), 'snapshot');
    },
  );

  test(
    'cached handles survive failed checks, retries and preparation',
    () async {
      final (wallet, native, _, _) = await openWallet();
      final cached = FakeCachedOutput();
      native.cacheReady = false;
      await expectLater(
        wallet.verifyCachedOutputs([cached]),
        throwsA(isA<WalletError>()),
      );
      expect(cached.isDisposed, isFalse);
      native.cacheReady = true;
      await wallet.verifyCachedOutputs([cached]);
      await wallet.prepareCachedSpend(
        payments: [Payment.public(recipient: owner, amount: BigInt.one)],
        cachedInputs: [cached],
      );
      expect(cached.isDisposed, isFalse);
      await wallet.verifyCachedOutputs([cached]);
    },
  );

  test(
    'UTXO listing and explicit merges preserve the selected order while queued',
    () async {
      final (wallet, native, _, _) = await openWallet();
      native.merging = true;
      native.utxos = [
        SpendableUtxo(
          id: 'b' * 64,
          mint: null,
          amount: BigInt.from(8),
          treeId: 3,
          mergeable: true,
        ),
        SpendableUtxo(
          id: 'a' * 64,
          mint: null,
          amount: BigInt.from(5),
          treeId: 3,
          mergeable: true,
        ),
      ];
      final utxos = await wallet.spendableUtxos();
      expect(utxos, native.utxos);
      final target = CacheTarget(
        sponsor: 'Sponsor',
        nonce: BigInt.one,
        treeId: 3,
        expiresAt: 2000000000,
        slot: 0,
        maxPriorityFeeLamports: BigInt.from(5000),
        computeUnitLimit: 400000,
      );
      native.holdBalances = Completer();
      final scan = wallet.balances();
      final ids = utxos.map((utxo) => utxo.id).toList();
      final merge = wallet.prepareCachedMerge(
        target: target,
        inputs: MergeInputs.exact(ids: ids),
      );
      ids[0] = 'c' * 64;
      native.holdBalances!.complete();
      await scan;
      await merge;
      expect(native.mergeInputs, MergeInputs.exact(ids: ['b' * 64, 'a' * 64]));
    },
  );

  test('passes the fee payer to prepare, not to the signing path', () async {
    final (wallet, native, signer, _) = await openWallet();
    native.spendSigners = const ['Backend', owner];

    final transaction = await wallet.prepareSpend(
      payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
      feePayer: 'Backend',
    );
    expect(native.spendFeePayer, 'Backend');
    expect(transaction.signers, ['Backend', owner]);

    final signatures = [
      Uint8List.fromList([1]),
      Uint8List.fromList([2]),
    ];
    expect(await wallet.submit(transaction, signatures), 'signature');
    expect(native.submitted.single.$2, signatures);
    expect(signer.requests, hasLength(1), reason: 'only the open was signed');
  });

  test('registration enables merging only when requested', () async {
    final (wallet, native, _, _) = await openWallet();
    native.status = RegistrationStatus.notRegistered;

    await wallet.prepareRegistration();
    await wallet.prepareRegistration(enableMerging: true);
    await wallet.prepareRegistration(enableMerging: false);

    expect(native.registrationMerging, [false, true, false]);
  });

  test(
    'registration passes another fee payer, null for this account',
    () async {
      final (wallet, native, _, _) = await openWallet();
      native.status = RegistrationStatus.notRegistered;

      await wallet.prepareRegistration();
      await wallet.prepareRegistration(feePayer: 'sponsor');

      expect(native.registrationFeePayers, [null, 'sponsor']);
    },
  );

  test('passes the priority fee of each call, null for the config', () async {
    final (wallet, native, _, _) = await openWallet();
    native.status = RegistrationStatus.notRegistered;
    final fee = BigInt.from(20000);

    await wallet.prepareRegistration(priorityFeeLamports: fee);
    final deposit = await wallet.prepareDeposit(
      BigInt.one,
      priorityFeeLamports: fee,
    );
    await wallet.deposit(BigInt.one);
    await wallet.prepareSpend(
      payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
      priorityFeeLamports: fee,
    );
    await wallet.spend(
      payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
      priorityFeeLamports: fee,
    );
    await wallet.prepareMerging(true, priorityFeeLamports: fee);
    native.merging = true;
    await wallet.prepareMerge(priorityFeeLamports: fee);
    await wallet.merge();
    expect(native.priorityFees, [fee, fee, null, fee, fee, fee, fee, null]);
    expect(deposit.priorityFeeLamports, fee);
  });

  test('a signed spend shows the signer every output in order', () async {
    final (wallet, _, signer, _) = await openWallet();
    final outputs = [
      Payment.public(recipient: 'R', amount: BigInt.one),
      Payment.private(recipient: 'Collector', amount: BigInt.two),
    ];

    await wallet.spend(payments: outputs, mint: 'Mint');
    expect(
      signer.requests.last.$2?.operation,
      Operation.spend(
        mint: 'Mint',
        payments: outputs,
        createdTokenAccounts: const [],
      ),
    );
  });

  test('refuses a transaction another key must sign', () async {
    final (wallet, native, signer, _) = await openWallet();
    native.spendSigners = const [owner, 'SomeoneElse'];

    await expectLater(
      wallet.spend(
        payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
      ),
      throwsStateError,
    );
    expect(signer.requests, hasLength(1), reason: 'only the open was signed');
    expect(native.submitted, isEmpty);
  });

  test('surfaces native failures as wallet exceptions', () async {
    final (wallet, native, _, _) = await openWallet();
    const unregistered = WalletError.recipientNotRegistered(
      recipient: 'Recipient',
    );
    native.spendError = unregistered;

    await expectLater(
      wallet.spend(
        payments: [Payment.private(recipient: 'Recipient', amount: BigInt.one)],
      ),
      throwsWalletError(unregistered),
    );
  });

  test('registers once and never replaces other keys', () async {
    final (wallet, native, signer, _) = await openWallet();

    native.status = RegistrationStatus.notRegistered;
    expect(await wallet.register(), 'signature');
    expect(signer.requests.last.$2?.operation, const Operation.registration());

    native.status = RegistrationStatus.registered;
    expect(await wallet.register(), isNull);

    native.status = RegistrationStatus.conflict;
    expect(await wallet.registrationStatus(), RegistrationStatus.conflict);
    await expectLater(
      wallet.register(),
      throwsWalletError(const WalletError.registrationConflict(owner: owner)),
    );
    expect(native.submitted, hasLength(1));
  });

  test('turns merging on once, then merges the UTXOs it names', () async {
    final (wallet, native, signer, _) = await openWallet();
    await expectLater(
      wallet.merge(),
      throwsWalletError(const WalletError.mergingDisabled()),
    );
    expect(await wallet.mergingEnabled(), isFalse);
    expect(await wallet.setMerging(true), 'signature');
    native.merging = true;
    expect(await wallet.setMerging(true), isNull);

    expect(await wallet.merge(mint: 'M', maxInputs: 8), 'signature');
    final prepared = await wallet.prepareMerge(feePayer: 'P');
    expect(native.merges, [('M', 8, null), (null, null, 'P')]);
    expect(prepared.message, [6]);
    expect(native.submitted, hasLength(2));
    // After the derivation message: the merging change and the merge.
    expect(signer.requests.skip(1).map((request) => request.$1), [
      [5],
      [6],
    ]);
  });

  test('a prepare that is proving when close is called fails', () async {
    final prepares = <Future<Object?> Function(SprWallet, FakeWallet)>[
      (wallet, native) => wallet.prepareSpend(
        payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
      ),
      (wallet, native) {
        native.status = RegistrationStatus.notRegistered;
        return wallet.prepareRegistration();
      },
      // Registered: the native call returns no transaction.
      (wallet, native) => wallet.prepareRegistration(),
    ];
    for (final prepare in prepares) {
      final (wallet, native, _, _) = await openWallet();
      native
        ..holdSpend = Completer()
        ..holdRegistration = Completer();
      final prepared = prepare(wallet, native);
      await Future<void>.delayed(Duration.zero);
      final closed = wallet.close();
      native.holdSpend!.complete();
      native.holdRegistration!.complete();

      await expectLater(
        prepared,
        throwsWalletError(const WalletError.walletClosed()),
      );
      await closed;
      expect(native.disposed, isTrue);
    }
  });

  test('close drains the running step and never signs after it', () async {
    final (wallet, native, signer, _) = await openWallet();
    native.holdSpend = Completer();

    final spend = wallet.spend(
      payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
    );
    final queued = wallet.balances();
    await Future<void>.delayed(Duration.zero);
    final closed = wallet.close();
    expect(wallet.isClosed, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(native.disposed, isFalse, reason: 'the proof is still running');

    native.holdSpend!.complete();
    await expectLater(
      spend,
      throwsWalletError(const WalletError.walletClosed()),
    );
    await expectLater(
      queued,
      throwsWalletError(const WalletError.walletClosed()),
    );
    await closed;
    expect(native.events, ['spend SOL', 'dispose']);
    expect(signer.requests, hasLength(1), reason: 'only the open was signed');
    expect(native.submitted, isEmpty);

    await expectLater(
      wallet.deposit(BigInt.one),
      throwsWalletError(const WalletError.walletClosed()),
    );
    expect(identical(wallet.close(), closed), isTrue);
  });

  test('the signer may call the wallet while it is asked', () async {
    final (wallet, native, signer, _) = await openWallet();
    signer.whenAsked = wallet.balances;

    final sent = wallet.spend(
      payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
    );

    expect(await sent.timeout(const Duration(seconds: 5)), 'signature');
    expect(native.events, ['spend SOL', 'balances start', 'balances end']);
  });

  test('a send that close interrupts keeps the outcome naming it', () async {
    const unknown = WalletError.transactionOutcomeUnknown(
      signature: 'sent',
      message: 'the response was lost',
    );
    final (wallet, native, _, _) = await openWallet();
    native
      ..holdSubmit = Completer()
      ..submitError = unknown;

    final spend = wallet.spend(
      payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
    );
    while (native.submitted.isEmpty) {
      await Future<void>.delayed(Duration.zero);
    }
    final closed = wallet.close();
    native.holdSubmit!.complete();

    await expectLater(spend, throwsWalletError(unknown));
    await closed;
  });

  test('a queued spend pays what it was called with', () async {
    final (wallet, native, _, _) = await openWallet();
    native.holdBalances = Completer();
    final balances = wallet.balances();
    final payments = [Payment.private(recipient: 'R', amount: BigInt.one)];

    final prepared = wallet.prepareSpend(payments: payments);
    payments.clear();
    native.holdBalances!.complete();
    await balances;

    expect(
      (await prepared).operation,
      Operation.spend(
        payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
        createdTokenAccounts: const [],
      ),
    );
  });

  test('runs operations one at a time and survives a failure', () async {
    final (wallet, native, _, _) = await openWallet();
    native.holdBalances = Completer();
    native.spendError = const WalletError.proofInvalid();

    final balances = wallet.balances();
    final spend = wallet.spend(
      payments: [Payment.private(recipient: 'R', amount: BigInt.one)],
    );
    final deposit = wallet.deposit(BigInt.one);
    await Future<void>.delayed(Duration.zero);
    expect(native.events, ['balances start']);

    native.holdBalances!.complete();
    await balances;
    await expectLater(spend, throwsA(isA<WalletError>()));
    expect(await deposit, 'signature');
    expect(native.events, ['balances start', 'balances end', 'spend SOL']);
  });
}

class _Unprintable {
  @override
  String toString() => throw StateError('unprintable');
}
