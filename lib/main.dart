import 'package:flutter/material.dart';

import 'app/bootstrap.dart';
import 'app/splash_screen.dart';
import 'app/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GeomeExploreApp());
}

class GeomeExploreApp extends StatelessWidget {
  const GeomeExploreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geome Explore',
      theme: AppTheme.light,
      home: const SplashScreen(initialize: initializeServices),
    );
  }
}
