import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spr_mobile/spr_mobile.dart';
import 'package:zolana_mobile_demo/sponsored_merge.dart';
import 'package:zolana_mobile_demo/spend_checks.dart';
import 'package:zolana_mobile_demo/encoding.dart';

void main() {
  test(
    'proxy auth is scoped, ciphertext is preserved, redirects are not followed',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final seen = <({String path, String? auth, List<int> body})>[];
      server.listen((request) async {
        final body = await request.fold<List<int>>(
          [],
          (bytes, chunk) => bytes..addAll(chunk),
        );
        seen.add((
          path: request.uri.path,
          auth: request.headers.value('x-sf-auth'),
          body: body,
        ));
        if (request.uri.path.endsWith('/redirect')) {
          request.response.statusCode = 302;
          request.response.headers.set('location', '/unexpected');
        } else {
          request.response.headers.set('spr-tee', '1');
          request.response.add([8, 9, 10]);
        }
        await request.response.close();
      });
      final backend = SponsoredBackend(
        Uri.parse('http://127.0.0.1:${server.port}/'),
        'example-auth',
      );
      addTearDown(() async {
        backend.close();
        await server.close(force: true);
      });
      Future<TransportResponse> send(String path) => backend.transport(
        TransportRequest(
          method: 'POST',
          url: 'http://127.0.0.1:${server.port}$path',
          headers: {'spr-tee': '1', 'spr-tee-enc': 'opaque', 'x-sync': 'true'},
          body: Uint8List.fromList([1, 2, 3]),
          timeoutMs: 1000,
        ),
      );
      final proof = await send('/v1/spr/prove/merge_8_1');
      expect(proof.body, [8, 9, 10]);
      expect(proof.headers['spr-tee'], '1');
      await send('/rpc');
      final redirect = await send('/v1/spr/redirect');
      expect(redirect.status, 302);
      expect(seen.map((r) => r.auth), ['example-auth', null, 'example-auth']);
      expect(seen.every((r) => r.body.join(',') == '1,2,3'), isTrue);
      expect(seen.any((r) => r.path == '/unexpected'), isFalse);
    },
  );

  test(
    'queued status GET keeps auth, encrypted headers and encoded job ID',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        expect(request.method, 'GET');
        expect(
          request.uri.toString(),
          '/v1/spr/prove/merge_24_1/status?jobId=job%2F1',
        );
        expect(request.headers.value('x-sf-auth'), 'example-auth');
        expect(request.headers.value('spr-tee-enc'), 'enc');
        expect(request.headers.value('spr-tee-ciphertext'), '010203');
        expect(
          await request.fold<List<int>>([], (all, chunk) => all..addAll(chunk)),
          isEmpty,
        );
        request.response.headers.set('spr-tee', 'v1');
        request.response.add([4, 5, 6]);
        await request.response.close();
      });
      final backend = SponsoredBackend(
        Uri.parse('http://127.0.0.1:${server.port}/'),
        'example-auth',
      );
      addTearDown(() async {
        backend.close();
        await server.close(force: true);
      });
      final response = await backend.transport(
        TransportRequest(
          method: 'GET',
          url: '${backend.proverUrl}/prove/merge_24_1/status?jobId=job%2F1',
          headers: {
            'spr-tee': 'v1',
            'spr-tee-enc': 'enc',
            'spr-tee-ciphertext': '010203',
          },
          body: Uint8List(0),
          timeoutMs: 1000,
        ),
      );
      expect(response.status, 200);
      expect(response.headers['spr-tee'], 'v1');
      expect(response.body, [4, 5, 6]);
    },
  );

  test('merge retries persist state before every relayer handoff', () async {
    final store = _Store();
    final backend = _Backend();
    final wallet = _Wallet();
    final flow = SponsoredFlow(
      wallet,
      _UnusedSigner(),
      backend,
      store,
      _UnusedChecks(),
    );
    await flow.start(rounds: 1, treeId: 0);
    store.failWrites = true;
    for (var retry = 0; retry < 2; retry++) {
      await expectLater(flow.mergeRounds(), throwsStateError);
      expect(backend.relays, 0);
    }
    store.failWrites = false;
    await flow.mergeRounds();
    expect(wallet.prepares, 1);
    expect(backend.relays, 1);
    expect(store.data!['phase'], 'ready');
  });

  test(
    'a merge that cannot land is refreshed once; a refused one is kept',
    () async {
      Future<(SponsoredFlow, _Backend, _Wallet, _Store)> started() async {
        final (store, backend, wallet) = (_Store(), _Backend(), _Wallet());
        final flow = SponsoredFlow(
          wallet,
          _UnusedSigner(),
          backend,
          store,
          _UnusedChecks(),
        );
        await flow.start(rounds: 1, treeId: 0);
        return (flow, backend, wallet, store);
      }

      for (final dead in ['expired', 'failed']) {
        final (flow, backend, wallet, store) = await started();
        backend.outcomes.add(dead);
        await flow.mergeRounds();
        expect(wallet.refreshes, 1);
        expect(backend.messages, [
          [1, 2, 3],
          [4, 5, 6],
        ]);
        expect((store.data!['merges'] as List).single['snapshot'], 'refreshed');
        expect(flow.phase, 'ready');
      }

      for (final kept in [
        ['rejected'],
        ['expired', 'expired'],
      ]) {
        final (flow, backend, wallet, _) = await started();
        backend.outcomes.addAll(kept);
        await expectLater(
          flow.mergeRounds(),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('Merge ${kept.last}; run retained for retry.'),
            ),
          ),
        );
        expect(wallet.refreshes, kept.length - 1);
        expect(flow.phase, 'merging');
        // The retry sends the bytes the run holds, and prepares nothing.
        await flow.mergeRounds();
        expect(wallet.prepares, 1);
        expect(backend.messages.last, backend.messages[kept.length - 1]);
        expect(flow.phase, 'ready');
      }
    },
  );

  test('an expired run is abandoned; a live or paid one is kept', () async {
    Future<(SponsoredFlow, _Backend, _Wallet, _Store)> merged(
      int expiresAt,
    ) async {
      final (store, wallet) = (_Store(), _Wallet());
      final backend = _Backend()..expiresAt = expiresAt;
      final flow = SponsoredFlow(
        wallet,
        _UnusedSigner(),
        backend,
        store,
        _UnusedChecks(),
      );
      await flow.start(rounds: 1, treeId: 0);
      await flow.mergeRounds();
      return (flow, backend, wallet, store);
    }

    final (flow, backend, wallet, store) = await merged(1);
    await flow.abandon();
    expect(backend.closed, ['run']);
    expect(wallet.released, 1);
    expect(store.data, isNull);
    expect(flow.phase, 'No active run');
    // The next run starts where the abandoned one stood.
    await flow.start(rounds: 1, treeId: 0);
    expect(backend.runs, 2);

    final (live, liveBackend, liveWallet, liveStore) = await merged(2000000000);
    await expectLater(live.abandon(), throwsStateError);
    liveStore.data!['paymentSignature'] = 'signature';
    final paid = SponsoredFlow(
      liveWallet,
      _UnusedSigner(),
      liveBackend..expiresAt = 1,
      liveStore,
      _UnusedChecks(),
    );
    await paid.restore();
    await expectLater(paid.abandon(), throwsStateError);
    expect(liveBackend.closed, isEmpty);
    expect(liveWallet.released, 0);
    expect(liveStore.data!['phase'], 'ready');
  });

  test('recovery resends saved bytes and retains state until completion is durable', () async {
    for (final replayFails in [false, true]) {
      final store = _Store()
        ..data = {
          'version': 1,
          'backend': 'https://backend.example/',
          'phase': 'submitted',
          'merges': [],
          'payment': 'payment-snapshot',
          'paymentSignature': base58Encode(List.filled(64, 7)),
        };
      final wallet = _Wallet()
        ..unknown = true
        ..replayFails = replayFails;
      final flow = SponsoredFlow(
        wallet,
        _UnusedSigner(),
        _Backend(),
        store,
        _UnusedChecks(),
      );
      await flow.restore();
      store.failCompletion = true;
      await expectLater(flow.reconcilePayment(), throwsStateError);
      expect(flow.complete, isFalse);
      expect(store.data!['phase'], 'submitted');
      expect(wallet.submissions.single, List.filled(64, 7));
      expect(wallet.prepares, 0);
      store.failCompletion = false;
      await flow.reconcilePayment();
      expect(flow.complete, isTrue);
      expect(store.data!['phase'], 'complete');
    }
  });

  test('run state survives restart and rejects tampered ciphertext', () async {
    final directory = await Directory.systemTemp.createTemp(
      'sponsored-state-test',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/run');
    final key = SecretKey(List.filled(32, 7));
    final store = SponsoredStore(file, key);
    final state = {
      'phase': 'submitted',
      'paymentSignature': 'saved-before-submission',
      'amount': '123456789',
    };
    await store.write(state);
    expect(await SponsoredStore(file, key).read(), state);
    expect(
      utf8.decode(await file.readAsBytes(), allowMalformed: true),
      isNot(contains('saved-before-submission')),
    );
    final bytes = await file.readAsBytes();
    bytes[20] ^= 1;
    await file.writeAsBytes(bytes);
    await expectLater(
      store.read(),
      throwsA(isA<SecretBoxAuthenticationError>()),
    );
  });

  test(
    'plans by tree before requesting a run and avoids singleton rounds',
    () async {
      final wallet = _Wallet();
      final backend = _Backend();
      final store = _Store();
      final flow = SponsoredFlow(
        wallet,
        _UnusedSigner(),
        backend,
        store,
        _UnusedChecks(),
      );
      wallet.utxos = [
        for (var i = 0; i < 4; i++)
          SpendableUtxo(
            id: 'utxo-$i',
            mint: null,
            amount: BigInt.from(10),
            treeId: i ~/ 2,
            mergeable: true,
          ),
      ];
      await expectLater(flow.start(rounds: 2, treeId: 0), throwsStateError);
      expect(backend.runs, 0);
      wallet.utxos = [
        for (var i = 0; i < 5; i++)
          SpendableUtxo(
            id: 'utxo-$i',
            mint: null,
            amount: BigInt.from(10),
            treeId: 0,
            mergeable: true,
          ),
        SpendableUtxo(
          id: 'data',
          mint: null,
          amount: BigInt.one,
          treeId: 0,
          mergeable: false,
        ),
        SpendableUtxo(
          id: 'other-mint',
          mint: 'token',
          amount: BigInt.one,
          treeId: 0,
          mergeable: true,
        ),
        SpendableUtxo(
          id: 'other-tree',
          mint: null,
          amount: BigInt.one,
          treeId: 1,
          mergeable: true,
        ),
      ];
      await flow.start(rounds: 2, treeId: 0, maxInputs: 4);
      expect(store.data!['inputIds'], [
        ['utxo-0', 'utxo-1', 'utxo-2'],
        ['utxo-3', 'utxo-4'],
      ]);
    },
  );

  test('a saved plan survives new arrivals, restart and retry without reselection', () async {
    final store = _Store();
    final backend = _Backend()..failSecondRelay = true;
    final wallet = _Wallet();
    var flow = SponsoredFlow(
      wallet,
      _UnusedSigner(),
      backend,
      store,
      _UnusedChecks(),
    );
    await flow.start(rounds: 2, treeId: 0, maxInputs: 2);
    final plan = jsonDecode(jsonEncode(store.data!['inputIds']));
    wallet.utxos.insert(
      0,
      SpendableUtxo(
        id: 'new-small-utxo',
        mint: null,
        amount: BigInt.one,
        treeId: 0,
        mergeable: true,
      ),
    );
    // Restart before preparation: none of the planned inputs are reserved yet.
    flow = SponsoredFlow(
      wallet,
      _UnusedSigner(),
      backend,
      store,
      _UnusedChecks(),
    );
    await flow.restore();
    await expectLater(flow.mergeRounds(), throwsStateError);
    expect(wallet.selections, plan);
    expect(store.data!['inputIds'], plan);
    // Restart after an ambiguous handoff: reuse prepared bytes, not a new proof.
    backend.failSecondRelay = false;
    flow = SponsoredFlow(
      wallet,
      _UnusedSigner(),
      backend,
      store,
      _UnusedChecks(),
    );
    await flow.restore();
    await flow.mergeRounds();
    expect(wallet.prepares, 2);
    expect(flow.phase, 'ready');
    expect(store.data!['inputIds'], plan);
  });
}

class _Store implements SponsoredStore {
  Map<String, dynamic>? data;
  bool failWrites = false, failCompletion = false;
  @override
  Future<Map<String, dynamic>?> read() async => data == null
      ? null
      : jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  @override
  Future<void> write(Map<String, dynamic> state) async {
    if (failWrites || (failCompletion && state['phase'] == 'complete')) {
      throw StateError('disk full');
    }
    data = jsonDecode(jsonEncode(state)) as Map<String, dynamic>;
  }

  @override
  Future<void> clear() async => data = null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Backend implements SponsoredBackend {
  int relays = 0, runs = 0;
  int expiresAt = 2000000000;
  bool failSecondRelay = false;

  /// The runs whose caches were closed.
  final closed = <String>[];

  /// What the next relays answer; `submitted` once empty.
  final outcomes = <String>[];
  final messages = <List<int>>[];
  @override
  Uri get base => Uri.parse('https://backend.example/');
  @override
  Future<Map<String, dynamic>> call(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    if (path == 'runs') {
      runs++;
      return {
        'id': 'run',
        'slots': body!['slots'],
        'target': {
          'sponsor': 'sponsor',
          'nonce': 1,
          'treeId': body['treeId'],
          'expiresAt': expiresAt,
          'maxPriorityFeeLamports': 10000,
          'computeUnitLimit': 400000,
        },
      };
    }
    if (path == 'runs/run/close') {
      closed.add('run');
      return {'signature': null};
    }
    expect(path, 'runs/run/merges');
    if (failSecondRelay && body!['slot'] == 1) {
      throw StateError('lost response');
    }
    relays++;
    messages.add(base64Decode(body!['message'] as String));
    return {
      'signature': 'merge-signature',
      'outcome': outcomes.isEmpty ? 'submitted' : outcomes.removeAt(0),
      'reason': 'Blockhash not found',
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Wallet implements SprWallet {
  int prepares = 0, refreshes = 0, released = 0;
  bool unknown = false, replayFails = false;
  final submissions = <List<int>>[];
  final selections = <List<String>>[];
  List<SpendableUtxo> utxos = [
    for (var i = 0; i < 4; i++)
      SpendableUtxo(
        id: 'utxo-$i',
        mint: null,
        amount: BigInt.from(10 + i),
        treeId: 0,
        mergeable: true,
      ),
  ];
  @override
  Future<List<SpendableUtxo>> spendableUtxos() async => utxos;
  @override
  String get solanaPublicKey => 'owner';
  @override
  Future<PreparedTransaction> prepareCachedMerge({
    required CacheTarget target,
    required MergeInputs inputs,
    BigInt? priorityFeeLamports,
  }) async {
    prepares++;
    selections.add(List.of((inputs as MergeInputs_Exact).ids));
    return _Transaction();
  }

  @override
  Future<PreparedTransaction> refresh(PreparedTransaction transaction) async {
    refreshes++;
    return _Transaction([4, 5, 6]);
  }

  @override
  Future<String> exportPreparedTransaction(
    PreparedTransaction transaction,
  ) async => transaction.message.first == 4 ? 'refreshed' : 'snapshot';
  @override
  Future<PreparedTransaction> restorePreparedTransaction(
    String snapshot,
  ) async => _Transaction();
  @override
  Future<void> verifyCachedOutputs(List<CachedOutput> outputs) async {}
  @override
  Future<void> release(PreparedTransaction transaction) async => released++;
  @override
  Future<void> confirm(
    PreparedTransaction transaction,
    String signature,
  ) async {
    if (unknown) {
      unknown = false;
      throw WalletError.transactionOutcomeUnknown(
        signature: signature,
        message: 'not found',
      );
    }
  }

  @override
  Future<String> submit(
    PreparedTransaction transaction,
    List<Uint8List> signatures,
  ) async {
    expect(transaction.message, [1, 2, 3]);
    submissions.add(signatures.single);
    if (replayFails) throw const WalletError.utxosAlreadySpent();
    return base58Encode(signatures.single);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Transaction implements PreparedTransaction {
  _Transaction([this.bytes = const [1, 2, 3]]);
  final List<int> bytes;
  @override
  Uint8List get message => Uint8List.fromList(bytes);
  @override
  CachedOutput get cachedOutput => _CachedOutput();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CachedOutput implements CachedOutput {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedSigner implements SolanaSigner {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedChecks implements SpendChecks {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
