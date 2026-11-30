import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../shared/widgets/app_logo.dart';

class WelcomeHero extends StatelessWidget {
  const WelcomeHero({super.key});

  static const Size _designSize = Size(390, 437);
  static const Color _sky = Color(0x3D1794EE);

  static const List<(double, double, double, double)> _layers = [
    (264.15, 137.52, 38.10, 31.55),
    (-29.99, 96.13, 452.00, 276.84),
    (76.28, 179.61, 79.29, 154.64),
    (9.40, 225.51, 55.58, 132.97),
    (161.54, 153.28, 88.77, 170.73),
    (337.19, 278.42, 52.59, 79.98),
    (-0.12, 186.62, 392.24, 199.19),
    (103.97, 393.25, 184.04, 28.71),
    (32.06, 310.46, 52.03, 73.51),
    (49.65, 338.35, 16.87, 61.66),
    (301.24, 305.01, 58.74, 82.99),
    (321.09, 336.53, 19.05, 69.61),
  ];

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _designSize.aspectRatio,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          child: SizedBox.fromSize(
            size: _designSize,
            child: Stack(
              children: [
                const Positioned(
                  left: -15,
                  top: -15,
                  width: 422,
                  height: 343,
                  child: ColoredBox(color: _sky),
                ),
                for (final (i, (left, top, width, height)) in _layers.indexed)
                  Positioned(
                    left: left,
                    top: top,
                    width: width,
                    height: height,
                    child: Opacity(
                      opacity: 0.8,
                      child: SvgPicture.asset(
                        'assets/images/illustrations/welcome/layer_${i + 1}.svg',
                      ),
                    ),
                  ),
                const Positioned(
                  left: 58,
                  top: 245,
                  child: AppLogo(width: 274, outlined: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
