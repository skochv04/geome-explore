import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });

  final String question;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        child: Text.rich(
          TextSpan(
            style: AppTextStyles.body.copyWith(color: AppColors.dark),
            children: [
              TextSpan(text: '$question '),
              TextSpan(
                text: action,
                style: AppTextStyles.bodySemiBold
                    .copyWith(color: AppColors.primary),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
