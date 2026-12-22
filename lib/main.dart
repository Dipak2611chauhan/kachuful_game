import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'i18n.dart';
import 'screens/root.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // All fonts are packed inside the app (assets/google_fonts), so it works offline.
  GoogleFonts.config.allowRuntimeFetching = false;
  initFallbackFonts();
  initI18n();
  await AppState.I.init();
  runApp(const KachufulApp());
}

class KachufulApp extends StatelessWidget {
  const KachufulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kachuful',
      navigatorKey: appNavigator,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) => RootFrame(child: child ?? const SizedBox.shrink()),
      home: const Shell(),
    );
  }
}
