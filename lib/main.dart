import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'vingo/app.dart';

/// Vingo — one Flutter app, built 1:1 from the Figma "Dev handoff" pages (see docs/VINGO_FINAL.md).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    // Portrait only, edge-to-edge, dark status-bar content.
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Color(0x00000000),
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));
  }
  runApp(const VingoFinalApp());
}
