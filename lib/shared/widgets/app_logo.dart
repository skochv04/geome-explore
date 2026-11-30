import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppLogo extends StatefulWidget {
  const AppLogo({
    super.key,
    this.width = 144,
    this.outlined = false,
    this.animateEye = false,
  });

  final double width;
  final bool outlined;
  final bool animateEye;

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo> with SingleTickerProviderStateMixin {
  static const _designWidth = 556.82;
  static const _designHeight = 137.3;
  static const _dir = 'assets/images/logo';

  AnimationController? _eye;

  @override
  void initState() {
    super.initState();
    if (widget.animateEye) {
      _eye = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2000),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _eye?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget eye = SvgPicture.asset('$_dir/eye.svg');
    if (_eye != null) {
      eye = RepaintBoundary(child: RotationTransition(turns: _eye!, child: eye));
    }

    return Semantics(
      label: 'geome explore',
      image: true,
      child: SizedBox(
        width: widget.width,
        height: widget.width * _designHeight / _designWidth,
        child: FittedBox(
          child: SizedBox(
            width: _designWidth,
            height: _designHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (widget.outlined) ...[
                  _layer(-4, 12.46, 564.085, 125.6, 'letters_outlined.svg'),
                  _layer(203.08, -4, 103.72, 144.648, 'pin_outlined.svg'),
                ] else ...[
                  _layer(0, 16.46, 555.844, 117.6, 'letters.svg'),
                  _layer(207.08, 0, 95.72, 134.06, 'pin.svg'),
                ],
                Positioned(
                  left: 232.97,
                  top: 26,
                  width: 44,
                  height: 44,
                  child: eye,
                ),
                _layer(419.4, 110.29, 135.215, 33.696, 'explore.svg'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _layer(double left, double top, double w, double h, String file) {
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: SvgPicture.asset('$_dir/$file'),
    );
  }
}
