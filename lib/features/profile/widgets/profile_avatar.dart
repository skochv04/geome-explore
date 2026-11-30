import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.username,
    this.imageUrl,
    this.onEditPhoto,
  });

  final String username;
  final String? imageUrl;
  final VoidCallback? onEditPhoto;

  static const double _size = 126;
  static const double _badgeSize = 38;

  @override
  Widget build(BuildContext context) {
    final initial = username.isNotEmpty ? username[0].toUpperCase() : '?';
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: _size / 2,
            backgroundColor: AppColors.lightBlue,
            foregroundImage: hasImage ? NetworkImage(imageUrl!) : null,
            child: Text(
              initial,
              style: AppTextStyles.headingXL.copyWith(
                fontSize: 48,
                color: AppColors.primary,
              ),
            ),
          ),
          Positioned(
            left: 91,
            top: 93,
            child: Material(
              color: AppColors.primary,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.white, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onEditPhoto,
                child: const SizedBox.square(
                  dimension: _badgeSize,
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    color: AppColors.white,
                    size: 18,
                    semanticLabel: 'Change photo',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
