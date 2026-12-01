import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/photo_gallery_screen.dart';
import '../../places/screens/place_details_screen.dart';
import '../data/post_details.dart';

class PostPlaceTile extends StatelessWidget {
  const PostPlaceTile({
    super.key,
    required this.entry,
    required this.number,
    this.isLast = true,
  });

  final PostPlace entry;
  final int number;
  final bool isLast;

  static const double _rail = 32;

  @override
  Widget build(BuildContext context) {
    final place = entry.place;
    final address = place?.address?.trim() ?? '';
    final description = entry.description?.trim() ?? '';

    return Stack(
      children: [
        if (!isLast)
          Positioned(
            left: _rail / 2 - 1,
            top: _rail + 4,
            bottom: 4,
            child: const SizedBox(
              width: 2,
              child: ColoredBox(color: AppColors.lightBlue),
            ),
          ),
        Positioned(left: 0, top: 0, child: _StepNumber(number: number)),
        Padding(
          padding: EdgeInsets.only(left: _rail + 12, bottom: isLast ? 0 : 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: place == null
                      ? null
                      : () => PlaceDetailsScreen.open(context, entry.placeId),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          place?.name ?? 'Place unavailable',
                          style: AppTextStyles.bodySemiBold.copyWith(
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      if (place != null)
                        const Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: AppColors.gray,
                        ),
                    ],
                  ),
                ),
              ),
              if (address.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.place_outlined,
                      size: 14,
                      color: AppColors.gray,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        address,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.gray,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (entry.photoUrls.isNotEmpty) ...[
                const SizedBox(height: 12),
                _StepPhotos(
                  urls: entry.photoUrls,
                  heroTagPrefix:
                      'post-place-${entry.id ?? '${entry.placeId}-${entry.position}'}',
                ),
              ],
              if (description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  description,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.dark,
                    height: 1.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StepNumber extends StatelessWidget {
  const _StepNumber({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: PostPlaceTile._rail,
      height: PostPlaceTile._rail,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$number',
        style: AppTextStyles.label.copyWith(color: AppColors.white),
      ),
    );
  }
}

class _StepPhotos extends StatelessWidget {
  const _StepPhotos({required this.urls, required this.heroTagPrefix});

  final List<String> urls;
  final String heroTagPrefix;

  Widget _photo(BuildContext context, int index) {
    return Semantics(
      button: true,
      label: 'Open photo ${index + 1} of ${urls.length}',
      child: GestureDetector(
        onTap: () => PhotoGalleryScreen.open(
          context,
          urls: urls,
          initialIndex: index,
          heroTagPrefix: heroTagPrefix,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Hero(
            tag: PhotoGalleryScreen.heroTag(heroTagPrefix, index),
            child: NetworkPhoto(urls: [urls[index]]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (urls.length == 1) {
      return AspectRatio(aspectRatio: 4 / 3, child: _photo(context, 0));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth * 0.78;
        final height = width * 3 / 4;
        return SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: urls.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) =>
                SizedBox(width: width, child: _photo(context, index)),
          ),
        );
      },
    );
  }
}
