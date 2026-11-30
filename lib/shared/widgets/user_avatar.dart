import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.username,
    this.imageUrl,
    this.size = 40,
    this.borderColor,
  });

  final String username;
  final String? imageUrl;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final initial = username.isNotEmpty ? username[0].toUpperCase() : '?';
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    final avatar = CircleAvatar(
      radius: size / 2,
      backgroundColor: AppColors.lightBlue,
      foregroundImage: hasImage ? NetworkImage(imageUrl!) : null,
      onForegroundImageError: hasImage ? (_, _) {} : null,
      child: Text(
        initial,
        style: AppTextStyles.headingXL.copyWith(
          fontSize: size * 0.38,
          color: AppColors.primary,
        ),
      ),
    );

    if (borderColor == null) return avatar;
    return DecoratedBox(
      decoration: BoxDecoration(color: borderColor, shape: BoxShape.circle),
      child: Padding(padding: const EdgeInsets.all(1.5), child: avatar),
    );
  }
}
