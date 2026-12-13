import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'app/gallery.dart';
import 'app/nav.dart';
import 'app/phone_frame.dart';
import 'app/registry.dart';
import 'app/shell.dart';
import 'app/types.dart';
import 'assets/images.dart';
import 'theme/theme.dart';
import 'vingo/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    // Expo app.json: portrait only, edge-to-edge, dark status-bar content.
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
  // Final Home + Events build (lib/vingo). The earlier design-review gallery is still at ?legacy=1 on web.
  runApp(readParams().containsKey('legacy') ? const VingoApp() : const VingoFinalApp());
}

/// Web deep links for review/QA:  ?screen=<id>  &scheme=dark  &bare=1 (no bezel)
Map<String, String> readParams() => kIsWeb ? Uri.base.queryParameters : const {};

class VingoApp extends StatelessWidget {
  const VingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final params = readParams();
    final scheme = params['scheme'];
    return WidgetsApp(
      title: 'Vingo',
      color: const Color(0xFF5A2EF5),
      debugShowCheckedModeBanner: false,
      // No route transitions: the app's own navigator draws everything (same as the RN build).
      builder: (context, _) => ThemeProvider(
        initial: scheme == 'dark' ? Scheme.dark : (scheme == 'light' ? Scheme.light : null),
        child: DefaultTextStyle(
          style: T.bodyMedium.style(const Color(0xFF222222)),
          child: _Themed(params: params),
        ),
      ),
    );
  }
}

class _Themed extends StatefulWidget {
  const _Themed({required this.params});
  final Map<String, String> params;

  @override
  State<_Themed> createState() => _ThemedState();
}

class _ThemedState extends State<_Themed> {
  late final NavController _nav;

  @override
  void initState() {
    super.initState();
    final wanted = widget.params['screen'];
    final initial = wanted != null && screens.any((s) => s.id == wanted) ? wanted : S.welcome;
    _nav = NavController(lookup: getScreen, initial: initial);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final a in allImageAssets) {
      precacheImage(AssetImage(a), context);
    }
  }

  @override
  void dispose() {
    _nav.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Nav(controller: _nav, child: _Main(params: widget.params));
}

class _Main extends StatefulWidget {
  const _Main({required this.params});
  final Map<String, String> params;

  @override
  State<_Main> createState() => _MainState();
}

class _MainState extends State<_Main> {
  late bool _galleryOpen = !widget.params.containsKey('screen');
  StreamSubscription<UserAccelerometerEvent>? _shake;
  DateTime _lastShake = DateTime(0);

  @override
  void initState() {
    super.initState();
    // Native dev builds: shake the device → Screen gallery (the RN dev-menu item).
    if (!kIsWeb && kDebugMode) {
      _shake = userAccelerometerEventStream().listen((e) {
        final g = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
        final now = DateTime.now();
        if (g > 18 && now.difference(_lastShake) > const Duration(seconds: 1)) {
          _lastShake = now;
          if (mounted) setState(() => _galleryOpen = true);
        }
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _shake?.cancel();
    super.dispose();
  }

  void _open(String id) {
    Nav.of(context).reset(id);
    setState(() => _galleryOpen = false);
  }

  void _run() {
    Nav.of(context).reset(S.welcome);
    setState(() => _galleryOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final side = GestureDetector(
      onTap: () => setState(() => _galleryOpen = true),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
          decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(999)),
          child: const Text('← Screen gallery',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(0xFFFFFFFF))),
        ),
      ),
    );
    return PhoneFrame(
      bare: widget.params.containsKey('bare'),
      side: kIsWeb && !_galleryOpen ? side : null,
      child: Stack(fit: StackFit.expand, children: [
        const Shell(),
        if (_galleryOpen) Positioned.fill(child: Gallery(onOpen: _open, onRun: _run)),
      ]),
    );
  }
}
