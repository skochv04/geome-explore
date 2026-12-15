import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/photo_overlay_button.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../explore/data/city_catalog.dart';
import '../../explore/widgets/category_icon.dart';
import '../../users/screens/user_profile_screen.dart';
import '../data/google_maps_route.dart';
import '../data/post_details.dart';
import 'post_place_tile.dart';
import 'route_map.dart';
import 'save_collection_button.dart';

class PostDetailsContent extends StatelessWidget {
  const PostDetailsContent({
    super.key,
    required this.details,
    this.onEdit,
    this.footer,
    this.saveCount = 0,
    this.commentCount = 0,
    this.onCommentsTap,
    this.onCategoryTap,
  });

  final PostDetails details;
  final VoidCallback? onEdit;
  final Widget? footer;
  final int saveCount;
  final int commentCount;
  final VoidCallback? onCommentsTap;
  final ValueChanged<PostCategory>? onCategoryTap;

  Future<void> _openRoute(BuildContext context, List<PostPlace> places) async {
    final route = GoogleMapsRoute.fromPlaces(places);
    if (route == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(
      route.uri,
      mode: LaunchMode.externalApplication,
    );
    messenger.hideCurrentSnackBar();
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    } else if (route.truncated) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Google Maps supports up to ${GoogleMapsRoute.maxStops} stops, '
            'so the route includes the first ${GoogleMapsRoute.maxStops}.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = details.post;
    final city = details.city;
    final author = details.authorUsername?.trim() ?? '';
    final authorId = details.authorId;
    final openAuthor = authorId == null
        ? null
        : () => UserProfileScreen.open(context, authorId);
    final description = post.description?.trim() ?? '';
    final places = details.places;
    final meta = [
      if (city != null) city.name,
      formatRelativeDate(post.createdAt),
      if (details.isEdited) 'edited',
    ].join(' · ');

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Cover(
          postId: post.id,
          urls: [post.coverUrl, city?.imageUrl],
          saveCount: saveCount,
          onEdit: onEdit,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(25, 20, 25, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: openAuthor,
                    child: UserAvatar(
                      username: author,
                      imageUrl: details.authorAvatarUrl,
                      size: 40,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: openAuthor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            author.isEmpty ? 'Unknown author' : author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySemiBold.copyWith(
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            meta,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.gray,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _Fact(
                    icon: Icons.schedule,
                    label: formatDuration(post.durationMinutes),
                    color: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                post.title,
                style: AppTextStyles.headingXL.copyWith(color: AppColors.dark),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Fact(
                    icon: Icons.place_outlined,
                    label: places.length == 1
                        ? '1 place'
                        : '${places.length} places',
                  ),
                  if (commentCount > 0)
                    Semantics(
                      button: true,
                      label: commentCount == 1
                          ? '1 comment'
                          : '$commentCount comments',
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onCommentsTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: _Fact(
                            icon: Icons.chat_bubble_outline,
                            label: '$commentCount',
                          ),
                        ),
                      ),
                    ),
                  for (final category in details.categories)
                    _CategoryChip(
                      label: category.name,
                      onTap: onCategoryTap == null
                          ? null
                          : () => onCategoryTap!(category),
                    ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  description,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.dark,
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 28),
              Text(
                'Route',
                style: AppTextStyles.heading.copyWith(color: AppColors.dark),
              ),
              const SizedBox(height: 16),
              if (RouteStop.fromPlaces(places).isNotEmpty) ...[
                RouteMapPreview(places: places),
                const SizedBox(height: 20),
              ],
              if (places.isEmpty)
                Text(
                  'No places available in this collection.',
                  style: AppTextStyles.body.copyWith(color: AppColors.gray),
                )
              else
                for (var index = 0; index < places.length; index++)
                  PostPlaceTile(
                    entry: places[index],
                    number: index + 1,
                    isLast: index == places.length - 1,
                  ),
              if (places.isNotEmpty) ...[
                const SizedBox(height: 32),
                AppButton(
                  label: 'Build route',
                  icon: Icons.navigation_outlined,
                  size: AppButtonSize.large,
                  onPressed: () => _openRoute(context, places),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Opens in',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.gray,
                      ),
                    ),
                    const SizedBox(width: 4),
                    SvgPicture.asset(
                      'assets/images/icons/google_maps.svg',
                      height: 13,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Google Maps',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.gray,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
              if (footer != null) ...[const SizedBox(height: 36), footer!],
            ],
          ),
        ),
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({
    required this.postId,
    required this.urls,
    required this.saveCount,
    this.onEdit,
  });

  final int postId;
  final List<String?> urls;
  final int saveCount;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkPhoto(urls: urls),
          Positioned(
            left: 6,
            right: 6,
            top: 6,
            child: Row(
              children: [
                PhotoOverlayButton(
                  size: 36,
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const Spacer(),
                if (onEdit != null && saveCount > 0)
                  PhotoOverlayButton(
                    size: 36,
                    tooltip: saveCount == 1
                        ? 'Saved by 1 person'
                        : 'Saved by $saveCount people',
                    onPressed: null,
                    label: formatCount(saveCount),
                    icon: const Icon(
                      Icons.bookmark,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                if (onEdit != null)
                  PhotoOverlayButton(
                    size: 36,
                    tooltip: 'Edit',
                    onPressed: onEdit!,
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  )
                else
                  SaveCollectionButton(
                    postId: postId,
                    size: 36,
                    count: saveCount,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.small.copyWith(
            color: color ?? AppColors.gray,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppColors.lightBlue,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(categoryIcon(label), size: 14, color: AppColors.primary),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
