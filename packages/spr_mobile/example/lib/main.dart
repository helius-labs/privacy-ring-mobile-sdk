import 'package:flutter/material.dart';
import 'package:spr_mobile/spr_mobile.dart';

import 'wallet_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initSprMobile();
  runApp(const ZolanaMobileDemo());
}

class ZolanaMobileDemo extends StatelessWidget {
  const ZolanaMobileDemo({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness brightness) => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.black,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ),
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'Zolana',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: const WalletScreen(),
    );
  }
}
