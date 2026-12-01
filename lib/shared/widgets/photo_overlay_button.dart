import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class PhotoOverlayButton extends StatelessWidget {
  const PhotoOverlayButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 30,
    this.tooltip,
  });

  final Widget icon;
  final VoidCallback onPressed;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.92),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 6,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(child: icon),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
