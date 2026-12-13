import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:spr_mobile/spr_mobile.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('clean consumer loads the native library and calls it', (
    tester,
  ) async {
    await initSprMobile();
    expect(await sdkVersion(), isNotEmpty);
    expect(await poseidonHash(inputs: [Uint8List(32)]), hasLength(32));
    // A native failure crosses the bridge as a WalletError.
    await expectLater(
      poseidonHash(inputs: [Uint8List(31)]),
      throwsA(isA<WalletError>()),
    );
  });
}
