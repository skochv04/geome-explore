import 'package:flutter/material.dart';

import '../../app/theme/app_text_styles.dart';

enum AppButtonVariant { primary, secondary }

enum AppButtonSize {
  regular(height: 40, radius: 16),
  large(height: 55, radius: 18);

  const AppButtonSize({required this.height, required this.radius});

  final double height;
  final double radius;

  TextStyle get textStyle =>
      this == regular ? AppTextStyles.button : AppTextStyles.buttonLarge;
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? action = isLoading ? null : onPressed;

    final Widget child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(size.radius),
    );

    return SizedBox(
      width: double.infinity,
      height: size.height,
      child: switch (variant) {
        AppButtonVariant.primary => FilledButton(
            onPressed: action,
            style: FilledButton.styleFrom(
              shape: shape,
              textStyle: size.textStyle,
            ),
            child: child,
          ),
        AppButtonVariant.secondary => OutlinedButton(
            onPressed: action,
            style: OutlinedButton.styleFrom(
              shape: shape,
              textStyle: size.textStyle,
            ),
            child: child,
          ),
      },
    );
  }
}
