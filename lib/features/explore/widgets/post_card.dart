import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../posts/screens/post_details_screen.dart';
import '../data/city_catalog.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, this.fallbackImageUrl});

  final CityPost post;
  final String? fallbackImageUrl;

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

  static String formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '$hours h' : '$hours h $rest min';
  }

  @override
  Widget build(BuildContext context) {
    final author = post.authorName;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PostDetailsScreen(postId: post.id),
        ),
      ),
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
                  _CoverImage(
                    urls: [
                      for (final url in [post.coverUrl, fallbackImageUrl])
                        if (url != null && url.trim().isNotEmpty) url,
                    ],
                  ),
                  Positioned(
                    left: 8,
                    right: 0,
                    bottom: 6,
                    child: Row(
                      children: [
                        if (author != null) ...[
                          UserAvatar(
                            username: author,
                            imageUrl: post.authorAvatarUrl,
                            size: 26,
                            borderColor: AppColors.white,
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
                  Positioned(
                    right: 2,
                    top: 2,
                    child: _SaveButton(
                      onPressed: () => ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Saving collections is not available yet.',
                            ),
                          ),
                        ),
                    ),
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
            Text(
              author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(color: AppColors.gray),
            ),
          ],
        ],
      ),
    );
  }
}

class _CoverImage extends StatelessWidget {
  const _CoverImage({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) {
      return const ColoredBox(
        color: AppColors.lightBlue,
        child: Icon(Icons.photo_outlined, color: AppColors.primary, size: 32),
      );
    }
    return Image.network(
      urls.first,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const ColoredBox(color: AppColors.lightBlue),
      errorBuilder: (context, error, stackTrace) =>
          _CoverImage(urls: urls.sublist(1)),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
            dimension: 30,
            child: Center(
              child: SvgPicture.asset(
                'assets/images/icons/bookmark.svg',
                width: 12,
                height: 17.6,
                semanticsLabel: 'Save collection',
                colorFilter: const ColorFilter.mode(
                  AppColors.primary,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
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
