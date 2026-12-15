import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF0054D2);
  static const Color secondary = Color(0xFF1A418E);
  static const Color white = Color(0xFFFFFFFF);

  static bool _isDark = false;

  static void useBrightness(Brightness brightness) =>
      _isDark = brightness == Brightness.dark;

  static Color get lightBlue =>
      _isDark ? const Color(0xFF1C2A42) : const Color(0xFFE7EEFA);
  static Color get background =>
      _isDark ? const Color(0xFF111418) : const Color(0xFFFBFDFF);
  static Color get surface =>
      _isDark ? const Color(0xFF1B1F25) : const Color(0xFFFFFFFF);

  static Color get dark =>
      _isDark ? const Color(0xFFE9ECF1) : const Color(0xFF323232);
  static Color get gray =>
      _isDark ? const Color(0xFFB0B6BF) : const Color(0xFF565656);
  static Color get middleGray =>
      _isDark ? const Color(0xFF8E949D) : const Color(0xFF737373);
  static Color get lightGray =>
      _isDark ? const Color(0xFF353B44) : const Color(0xFFD8D8D8);
}
