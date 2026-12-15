import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/photo_gallery_screen.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../explore/widgets/post_carousel.dart';
import '../../posts/screens/post_details_screen.dart';
import '../../users/screens/user_profile_screen.dart';
import '../data/place_details.dart';
import '../data/place_repository.dart';
import '../data/place_tip.dart';

class PlaceDetailsScreen extends StatefulWidget {
  const PlaceDetailsScreen({super.key, required this.placeId, this.repository});

  final int placeId;
  final PlaceRepository? repository;

  static Future<void> open(BuildContext context, int placeId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PlaceDetailsScreen(placeId: placeId),
        ),
      );

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  late Future<PlaceDetails?> _future = _load();

  Future<PlaceDetails?> _load() =>
      (widget.repository ?? PlaceRepository.instance).getPlaceDetails(
        widget.placeId,
      );

  void _reload() => setState(() => _future = _load());

  Future<void> _openMaps(PlaceDetails place) async {
    final opened = await launchUrl(
      place.mapsUri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<PlaceDetails?>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return AppBackButton.above(
                const Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return AppBackButton.above(
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Could not load this place. Please try again.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        AppButton(label: 'Try again', onPressed: _reload),
                      ],
                    ),
                  ),
                ),
              );
            }
            final place = snapshot.data;
            if (place == null) {
              return AppBackButton.above(
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Place not found.'),
                  ),
                ),
              );
            }
            return _content(place);
          },
        ),
      ),
    );
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 12),
    child: Text(
      text,
      style: AppTextStyles.heading.copyWith(color: AppColors.dark),
    ),
  );

  Widget _content(PlaceDetails place) {
    final address = place.address?.trim() ?? '';
    final city = place.city;

    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 8, 25, 24),
      children: [
        const AppBackButton(),
        const SizedBox(height: 4),
        Text(
          place.name,
          style: AppTextStyles.headingXL.copyWith(color: AppColors.dark),
        ),
        if (address.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.place_outlined, size: 16, color: AppColors.gray),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  address,
                  style: AppTextStyles.body.copyWith(color: AppColors.gray),
                ),
              ),
            ],
          ),
        ],
        if (city != null) ...[
          const SizedBox(height: 4),
          Text(
            '${city.name}, ${city.country}',
            style: AppTextStyles.caption.copyWith(color: AppColors.gray),
          ),
        ],
        const SizedBox(height: 20),
        AppButton(
          label: 'Open in Google Maps',
          icon: Icons.map_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: () => _openMaps(place),
        ),
        if (place.photoUrls.isNotEmpty) ...[
          _heading('Photos'),
          _PlacePhotos(placeId: place.id, urls: place.photoUrls),
        ],
        _heading('Collections with this place'),
        if (place.collections.isEmpty)
          Text(
            'This place is not in any collection yet.',
            style: AppTextStyles.body.copyWith(color: AppColors.gray),
          )
        else
          PostCarousel(
            posts: place.collections,
            fallbackImageUrl: city?.imageUrl,
            edgePadding: 25,
            onPostClosed: _reload,
          ),
        if (place.tips.isNotEmpty) ...[
          _heading('What people say'),
          for (final tip in place.tips) ...[
            _PlaceTipCard(tip: tip, onClosed: _reload),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _PlacePhotos extends StatelessWidget {
  const _PlacePhotos({required this.placeId, required this.urls});

  final int placeId;
  final List<String> urls;

  static const double _height = 120;

  @override
  Widget build(BuildContext context) {
    final heroTagPrefix = 'place-$placeId';
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) => Semantics(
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
              child: SizedBox(
                width: _height * 4 / 3,
                child: Hero(
                  tag: PhotoGalleryScreen.heroTag(heroTagPrefix, index),
                  child: NetworkPhoto(urls: [urls[index]]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceTipCard extends StatelessWidget {
  const _PlaceTipCard({required this.tip, required this.onClosed});

  final PlaceTip tip;
  final VoidCallback onClosed;

  Future<void> _openCollection(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PostDetailsScreen(postId: tip.postId),
      ),
    );
    onClosed();
  }

  @override
  Widget build(BuildContext context) {
    final author = tip.authorName?.trim() ?? '';
    final authorId = tip.authorId;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.lightGray),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openCollection(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: authorId == null
                        ? null
                        : () => UserProfileScreen.open(context, authorId),
                    child: UserAvatar(
                      username: author,
                      imageUrl: tip.authorAvatarUrl,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: authorId == null
                              ? null
                              : () => UserProfileScreen.open(context, authorId),
                          child: Text(
                            author.isEmpty ? 'Unknown author' : author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySemiBold.copyWith(
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                        Text(
                          'in ${tip.postTitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.gray),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tip.text,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.dark,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
