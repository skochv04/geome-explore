import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

enum SocialProvider {
  google('Google', 'assets/images/icons/google.svg', Size(23.93, 24.95)),
  facebook('Facebook', 'assets/images/icons/facebook.svg', Size(29, 29));

  const SocialProvider(this.displayName, this.iconAsset, this.iconSize);

  final String displayName;
  final String iconAsset;
  final Size iconSize;
}

void showAuthComingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$feature is not available yet.')));
}

class SocialAuthButton extends StatelessWidget {
  const SocialAuthButton({
    super.key,
    required this.provider,
    required this.label,
    required this.onPressed,
  });

  final SocialProvider provider;
  final String label;
  final VoidCallback? onPressed;

  static const double _iconCenterX = 42;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          foregroundColor: AppColors.gray,
          side: const BorderSide(color: AppColors.lightGray),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: SizedBox.expand(
          child: Stack(
            children: [
              Positioned(
                left: _iconCenterX - provider.iconSize.width / 2,
                top: 0,
                bottom: 0,
                child: Center(
                  child: SvgPicture.asset(
                    provider.iconAsset,
                    width: provider.iconSize.width,
                    height: provider.iconSize.height,
                  ),
                ),
              ),
              Positioned.fill(
                left: 26,
                child: Center(
                  child: Text(
                    label,
                    style: AppTextStyles.small.copyWith(color: AppColors.gray),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
