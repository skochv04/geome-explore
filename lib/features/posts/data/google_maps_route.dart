import 'post_details.dart';

class GoogleMapsRoute {
  const GoogleMapsRoute({required this.uri, required this.truncated});

  static const maxStops = 10;

  final Uri uri;
  final bool truncated;

  static GoogleMapsRoute? fromPlaces(List<PostPlace> places) {
    final stops = places.where((entry) => entry.place != null).toList();
    if (stops.isEmpty) return null;

    final used = stops.take(maxStops).toList();
    final destination = used.last;
    final waypoints = used.sublist(0, used.length - 1);
    final destinationId = _placeId(destination);
    final waypointIds = [for (final entry in waypoints) _placeId(entry)];
    final sendWaypointIds =
        waypoints.isNotEmpty && waypointIds.every((id) => id != null);

    return GoogleMapsRoute(
      truncated: stops.length > maxStops,
      uri: Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': _location(
          destination,
          withPlaceId: destinationId != null,
        ),
        'destination_place_id': ?destinationId,
        if (waypoints.isNotEmpty)
          'waypoints': [
            for (final entry in waypoints)
              _location(entry, withPlaceId: sendWaypointIds),
          ].join('|'),
        if (sendWaypointIds) 'waypoint_place_ids': waypointIds.join('|'),
        'travelmode': 'walking',
      }),
    );
  }

  static String _location(PostPlace entry, {required bool withPlaceId}) {
    final place = entry.place!;
    final coordinates = place.latitude != null && place.longitude != null
        ? '${place.latitude},${place.longitude}'
        : null;
    if (withPlaceId && coordinates != null) return coordinates;
    final address = place.address?.trim() ?? '';
    if (address.isNotEmpty) return '${place.name}, $address';
    return coordinates ?? place.name;
  }

  static String? _placeId(PostPlace entry) {
    final id = entry.place?.googlePlaceId?.trim() ?? '';
    return id.isEmpty ? null : id;
  }
}
