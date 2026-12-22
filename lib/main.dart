import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'vingo/app.dart';
import 'vingo/theme.dart';

/// Vingo — one Flutter app, built 1:1 from the Figma "Dev handoff" pages (see docs/VINGO_FINAL.md).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    // Portrait only, edge-to-edge, dark status-bar content (white in dark mode, see VTheme.systemUi).
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(VTheme.systemUi);
  }
  runApp(const VingoFinalApp());
}
