import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

class PhotoOverlayButton extends StatelessWidget {
  const PhotoOverlayButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 30,
    this.tooltip,
    this.label,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final double size;
  final String? tooltip;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(size / 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 6,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: label == null
              ? SizedBox.square(
                  dimension: size,
                  child: Center(child: icon),
                )
              : SizedBox(
                  height: size,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: size * 0.28),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icon,
                        const SizedBox(width: 5),
                        Text(
                          label,
                          style: AppTextStyles.bodySemiBold.copyWith(
                            color: AppColors.primary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
