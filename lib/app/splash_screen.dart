import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../shared/widgets/app_button.dart';
import '../shared/widgets/app_logo.dart';
import 'main_screen.dart';
import 'theme/app_colors.dart';
import 'widgets/loading_bar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.initialize,
    this.minDuration = const Duration(milliseconds: 1800),
  });

  final Future<void> Function() initialize;
  final Duration minDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: widget.minDuration);
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat(reverse: true);

  Object? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _progress.dispose();
    _drift.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      await Future.wait([
        widget.initialize(),
        _progress.forward(from: 0).orCancel,
      ]);
    } on TickerCanceled {
      return;
    } catch (e) {
      debugPrint('Startup failed: $e');
      if (mounted) setState(() => _error = e);
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => const MainScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _retry() {
    setState(() => _error = null);
    _start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          return Stack(
            children: [
              _DriftingSkyline(
                animation: _drift,
                screenWidth: constraints.maxWidth,
                height: height * 409.19 / 866,
              ),
              Positioned(
                left: 0,
                right: 0,
                top: height * 310 / 866,
                child: Column(
                  children: [
                    const AppLogo(width: 261, animateEye: true),
                    const SizedBox(height: 24),
                    if (_error == null)
                      AnimatedBuilder(
                        animation: _progress,
                        builder: (_, _) => LoadingBar(
                          progress:
                              Curves.easeInOut.transform(_progress.value),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 64),
                        child: Column(
                          children: [
                            const Text(
                              "Couldn't start the app.",
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            AppButton(label: 'Try again', onPressed: _retry),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DriftingSkyline extends StatelessWidget {
  const _DriftingSkyline({
    required this.animation,
    required this.screenWidth,
    required this.height,
  });

  final Animation<double> animation;
  final double screenWidth;
  final double height;

  static const double _aspectRatio = 1152 / 393.478;
  static const double _maxDrift = 480;

  @override
  Widget build(BuildContext context) {
    final width = height * _aspectRatio;
    final drift = (width - screenWidth).clamp(0.0, _maxDrift);

    return Positioned(
      left: 0,
      bottom: 0,
      width: width,
      height: height,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: animation,
          builder: (_, child) => Transform.translate(
            offset: Offset(
              -drift * Curves.easeInOut.transform(animation.value),
              0,
            ),
            child: child,
          ),
          child: SvgPicture.asset(
            'assets/images/illustrations/skyline.svg',
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}
