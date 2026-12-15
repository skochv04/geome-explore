import 'package:flutter/material.dart';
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
    with WidgetsBindingObserver {
  final _theme = ThemeController.instance;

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

  void _onThemeChanged() {
    if (!mounted) return;
    setState(() {});
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _brightness;
    final isDark = brightness == Brightness.dark;
    return MaterialApp(
      title: 'Geome Explore',
      theme: AppTheme.of(brightness),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: brightness,
        ),
        child: child!,
      ),
      home: const SplashScreen(initialize: initializeServices),
    );
  }
}
