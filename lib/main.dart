import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'app/bootstrap.dart';
import 'app/splash_screen.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/theme_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GeomeExploreApp());
}

class GeomeExploreApp extends StatefulWidget {
  const GeomeExploreApp({super.key});

  @override
  State<GeomeExploreApp> createState() => _GeomeExploreAppState();
}

class _GeomeExploreAppState extends State<GeomeExploreApp>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _theme = ThemeController.instance;
  final _screenKey = GlobalKey();
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..addStatusListener(_onFadeStatus);
  late final _snapshotOpacity = ReverseAnimation(
    CurvedAnimation(parent: _fade, curve: Curves.easeOut),
  );
  ui.Image? _snapshot;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _theme.addListener(_onThemeChanged);
    _theme.restore();
  }

  @override
  void dispose() {
    _theme.removeListener(_onThemeChanged);
    WidgetsBinding.instance.removeObserver(this);
    _fade.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (_theme.mode == ThemeMode.system) _onThemeChanged();
  }

  Brightness get _brightness => switch (_theme.mode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
  };

  Future<ui.Image?> _captureScreen() async {
    final boundary = _screenKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.attached) return null;
    try {
      return await boundary.toImage(
        pixelRatio: View.of(context).devicePixelRatio,
      );
    } catch (_) {
      return null;
    }
  }

  void _onFadeStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final snapshot = _snapshot;
    setState(() => _snapshot = null);
    snapshot?.dispose();
  }

  Future<void> _onThemeChanged() async {
    if (!mounted) return;
    final snapshot = await _captureScreen();
    if (!mounted) {
      snapshot?.dispose();
      return;
    }
    final previous = _snapshot;
    setState(() => _snapshot = snapshot);
    previous?.dispose();
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    if (snapshot != null) _fade.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _brightness;
    final isDark = brightness == Brightness.dark;
    return MaterialApp(
      title: 'Geome Explore',
      theme: AppTheme.of(brightness),
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: brightness,
        ),
        child: Stack(
          textDirection: TextDirection.ltr,
          fit: StackFit.expand,
          children: [
            RepaintBoundary(key: _screenKey, child: child!),
            if (_snapshot case final snapshot?)
              IgnorePointer(
                child: FadeTransition(
                  opacity: _snapshotOpacity,
                  child: RawImage(image: snapshot, fit: BoxFit.fill),
                ),
              ),
          ],
        ),
      ),
      home: const SplashScreen(initialize: initializeServices),
    );
  }
}
