import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class LoadingBar extends StatelessWidget {
  const LoadingBar({super.key, required this.progress, this.width = 224});

  final double progress;
  final double width;

  static const double _minFill = 0.045;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 21,
      padding: const EdgeInsets.symmetric(horizontal: 3.7, vertical: 3.2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(2, 2),
            blurRadius: 5,
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: progress.clamp(_minFill, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(7.3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
