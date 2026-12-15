import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/photo_gallery_screen.dart';
import '../../explore/widgets/post_grid.dart';
import '../data/place_details.dart';
import '../data/place_repository.dart';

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
              return _withBackButton(
                const Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return _withBackButton(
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
              return _withBackButton(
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

  Widget _withBackButton(Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(25, 8, 25, 0),
        child: _BackButton(),
      ),
      Expanded(child: child),
    ],
  );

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
        const _BackButton(),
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
              const Icon(Icons.place_outlined, size: 16, color: AppColors.gray),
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
          PostGrid(
            posts: place.collections,
            fallbackImageUrl: city?.imageUrl,
            onPostClosed: _reload,
          ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.translate(
        offset: const Offset(-12, 0),
        child: IconButton(
          tooltip: 'Back',
          color: AppColors.dark,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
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
