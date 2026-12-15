import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/photo_overlay_button.dart';
import '../../places/screens/place_details_screen.dart';
import '../data/post_details.dart';

class RouteStop {
  const RouteStop({
    required this.number,
    required this.entry,
    required this.point,
    this.shift = 0,
  });

  static const double _closeMeters = 100;
  static const double _shiftStep = 16;

  final int number;
  final PostPlace entry;
  final LatLng point;
  final double shift;

  static List<RouteStop> fromPlaces(List<PostPlace> places) {
    const distance = Distance();
    final stops = <RouteStop>[];
    for (var index = 0; index < places.length; index++) {
      final place = places[index].place;
      if (place?.latitude == null || place?.longitude == null) continue;
      final point = LatLng(place!.latitude!, place.longitude!);
      final close = stops
          .where((stop) => distance.distance(stop.point, point) < _closeMeters)
          .length;
      stops.add(
        RouteStop(
          number: index + 1,
          entry: places[index],
          point: point,
          shift: close * _shiftStep,
        ),
      );
    }
    return stops;
  }
}

class RouteMapPreview extends StatelessWidget {
  const RouteMapPreview({super.key, required this.places});

  final List<PostPlace> places;

  @override
  Widget build(BuildContext context) {
    final stops = RouteStop.fromPlaces(places);
    if (stops.isEmpty) return const SizedBox.shrink();
    final missing = places.length - stops.length;

    void open() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RouteMapScreen(stops: stops)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: 'Open route map',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 200,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _RouteMap(stops: stops, interactive: false, onMapTap: open),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: PhotoOverlayButton(
                      size: 32,
                      tooltip: 'Full screen map',
                      onPressed: open,
                      icon: const Icon(
                        Icons.open_in_full,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (missing > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              missing == 1
                  ? '1 place has no location and is not on the map.'
                  : '$missing places have no location and are not on the map.',
              style: AppTextStyles.caption.copyWith(color: AppColors.gray),
            ),
          ),
      ],
    );
  }
}

class RouteMapScreen extends StatefulWidget {
  const RouteMapScreen({super.key, required this.stops});

  final List<RouteStop> stops;

  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  RouteStop? _selected;

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _RouteMap(
            stops: widget.stops,
            interactive: true,
            selected: selected,
            onStopTap: (stop) => setState(() => _selected = stop),
            onMapTap: () => setState(() => _selected = null),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: PhotoOverlayButton(
                  size: 40,
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          if (selected != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: SafeArea(child: _StopCard(stop: selected)),
            ),
        ],
      ),
    );
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap({
    required this.stops,
    required this.interactive,
    this.selected,
    this.onStopTap,
    this.onMapTap,
  });

  final List<RouteStop> stops;
  final bool interactive;
  final RouteStop? selected;
  final ValueChanged<RouteStop>? onStopTap;
  final VoidCallback? onMapTap;

  static const double _markerSize = 26;

  static final _copyright = Uri.parse(
    'https://www.openstreetmap.org/copyright',
  );

  @override
  Widget build(BuildContext context) {
    final points = [for (final stop in stops) stop.point];
    return FlutterMap(
      options: MapOptions(
        backgroundColor: AppColors.lightBlue,
        initialCenter: points.first,
        initialZoom: 15,
        initialCameraFit: points.length > 1
            ? CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(points),
                padding: const EdgeInsets.all(40),
                maxZoom: 16,
              )
            : null,
        interactionOptions: InteractionOptions(
          flags: interactive
              ? InteractiveFlag.all & ~InteractiveFlag.rotate
              : InteractiveFlag.none,
        ),
        onTap: onMapTap == null ? null : (_, _) => onMapTap!(),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.geome_explore',
          maxZoom: 19,
        ),
        if (points.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: points,
                strokeWidth: 3,
                color: AppColors.primary.withValues(alpha: 0.75),
                pattern: StrokePattern.dashed(segments: const [10, 8]),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (final stop in stops)
              Marker(
                point: stop.point,
                width: _markerSize + 2 * stop.shift,
                height: _markerSize,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox.square(
                    dimension: _markerSize,
                    child: _StopMarker(
                      number: stop.number,
                      selected: identical(stop, selected),
                      onTap: onStopTap == null ? null : () => onStopTap!(stop),
                    ),
                  ),
                ),
              ),
          ],
        ),
        SimpleAttributionLayer(
          backgroundColor: AppColors.white.withValues(alpha: 0.8),
          foregroundColor: AppColors.gray,
          builder: (context) => GestureDetector(
            onTap: () => launchUrl(_copyright),
            child: const Text(
              '© OpenStreetMap',
              style: TextStyle(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}

class _StopMarker extends StatelessWidget {
  const _StopMarker({required this.number, required this.selected, this.onTap});

  final int number;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final marker = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.secondary : AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 1.75),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        '$number',
        style: AppTextStyles.label.copyWith(color: AppColors.white),
      ),
    );
    if (onTap == null) return marker;
    return Semantics(
      button: true,
      label: 'Stop $number',
      child: GestureDetector(onTap: onTap, child: marker),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.stop});

  final RouteStop stop;

  @override
  Widget build(BuildContext context) {
    final place = stop.entry.place;
    final address = place?.address?.trim() ?? '';
    return Material(
      color: AppColors.white,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PlaceDetailsScreen.open(context, stop.entry.placeId),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${stop.number}',
                  style: AppTextStyles.label.copyWith(color: AppColors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      place?.name ?? 'Place unavailable',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySemiBold.copyWith(
                        color: AppColors.dark,
                      ),
                    ),
                    if (address.isNotEmpty)
                      Text(
                        address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.gray,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.gray),
            ],
          ),
        ),
      ),
    );
  }
}
