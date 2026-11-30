import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/widgets/user_avatar.dart';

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
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          UserAvatar(username: username, imageUrl: imageUrl, size: _size),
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
