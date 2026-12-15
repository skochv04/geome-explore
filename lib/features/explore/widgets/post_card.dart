import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../auth/data/auth_repository.dart';
import '../../posts/screens/post_details_screen.dart';
import '../../posts/widgets/save_collection_button.dart';
import '../../users/screens/user_profile_screen.dart';
import '../data/city_catalog.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    this.fallbackImageUrl,
    this.onClosed,
  });

  final CityPost post;
  final String? fallbackImageUrl;
  final VoidCallback? onClosed;

  static const double _imageAspectRatio = 16 / 10;
  static const double _titleHeight = 30;
  static const double _authorHeight = 16;

  static double heightFor(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    return width / _imageAspectRatio +
        8 +
        scaler.scale(_titleHeight) +
        2 +
        scaler.scale(_authorHeight) +
        4;
  }

  bool get _isOwn =>
      post.authorId != null &&
      post.authorId == AuthRepository.instance.currentUser?.id;

  VoidCallback? _openAuthor(BuildContext context) {
    final authorId = post.authorId;
    if (authorId == null) return null;
    return () => UserProfileScreen.open(context, authorId);
  }

  @override
  Widget build(BuildContext context) {
    final author = post.authorName;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PostDetailsScreen(postId: post.id),
          ),
        );
        onClosed?.call();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: _imageAspectRatio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkPhoto(
                    urls: [
                      post.coverUrl,
                      fallbackImageUrl ?? post.cityImageUrl,
                    ],
                  ),
                  Positioned(
                    left: 8,
                    right: 0,
                    bottom: 6,
                    child: Row(
                      children: [
                        if (author != null) ...[
                          GestureDetector(
                            onTap: _openAuthor(context),
                            child: UserAvatar(
                              username: author,
                              imageUrl: post.authorAvatarUrl,
                              size: 26,
                              borderColor: AppColors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: _DurationBadge(
                              label: formatDuration(post.durationMinutes),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!_isOwn)
                    Positioned(
                      right: 2,
                      top: 2,
                      child: SaveCollectionButton(postId: post.id),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            post.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(color: AppColors.dark),
          ),
          if (author != null) ...[
            const SizedBox(height: 2),
            GestureDetector(
              onTap: _openAuthor(context),
              child: Text(
                author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(color: AppColors.gray),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DurationBadge extends StatelessWidget {
  const _DurationBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.horizontal(left: Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.schedule, size: 12, color: AppColors.white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
