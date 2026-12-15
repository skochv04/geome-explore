import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/posts/data/google_maps_route.dart';
import 'package:geome_explore/features/posts/data/post_details.dart';

PostPlace _step(
  int id,
  String name, {
  double? lat,
  double? lng,
  String? placeId,
  String? address,
}) => PostPlace(
  placeId: id,
  position: id,
  place: CityPlace(
    id: id,
    name: name,
    address: address,
    latitude: lat,
    longitude: lng,
    googlePlaceId: placeId,
  ),
);

void main() {
  test('walks through all stops in order from the current location', () {
    final route = GoogleMapsRoute.fromPlaces([
      _step(1, 'Rynek', lat: 50.0619, lng: 19.9368, placeId: 'A'),
      _step(2, 'Sukiennice', lat: 50.0617, lng: 19.9373, placeId: 'B'),
      _step(3, 'Wawel', lat: 50.0541, lng: 19.9354, placeId: 'C'),
    ])!;
    final query = route.uri.queryParameters;

    expect(route.uri.host, 'www.google.com');
    expect(route.uri.path, '/maps/dir/');
    expect(query['api'], '1');
    expect(query.containsKey('origin'), isFalse);
    expect(query['destination'], '50.0541,19.9354');
    expect(query['destination_place_id'], 'C');
    expect(query['waypoints'], '50.0619,19.9368|50.0617,19.9373');
    expect(query['waypoint_place_ids'], 'A|B');
    expect(query['travelmode'], 'walking');
    expect(route.truncated, isFalse);
  });

  test('a stop without a Google place ID is passed by name and address', () {
    final route = GoogleMapsRoute.fromPlaces([
      _step(1, 'Rynek', lat: 50.0619, lng: 19.9368, placeId: 'A'),
      _step(
        2,
        'Wawel Royal Castle',
        lat: 50.0541,
        lng: 19.9354,
        address: 'Wawel 5, Kraków',
      ),
    ])!;
    final query = route.uri.queryParameters;

    expect(query['destination'], 'Wawel Royal Castle, Wawel 5, Kraków');
    expect(query.containsKey('destination_place_id'), isFalse);
    expect(query['waypoints'], '50.0619,19.9368');
    expect(query['waypoint_place_ids'], 'A');
  });

  test('places without coordinates are passed by name and address', () {
    final route = GoogleMapsRoute.fromPlaces([
      _step(1, 'Plac Nowy', address: 'Plac Nowy, Kraków'),
      _step(2, 'Wawel', lat: 50.0541, lng: 19.9354, placeId: 'C'),
    ])!;
    final query = route.uri.queryParameters;

    expect(query['waypoints'], 'Plac Nowy, Plac Nowy, Kraków');
    expect(query.containsKey('waypoint_place_ids'), isFalse);
    expect(query['destination_place_id'], 'C');
  });

  test('a single place becomes the destination', () {
    final route = GoogleMapsRoute.fromPlaces([_step(1, 'Wawel')])!;

    expect(route.uri.queryParameters['destination'], 'Wawel');
    expect(route.uri.queryParameters.containsKey('waypoints'), isFalse);
  });

  test('long routes are cut to the Google Maps limit', () {
    final route = GoogleMapsRoute.fromPlaces([
      for (var i = 1; i <= 12; i++) _step(i, 'Place $i'),
    ])!;

    expect(route.truncated, isTrue);
    expect(route.uri.queryParameters['destination'], 'Place 10');
    expect(route.uri.queryParameters['waypoints']!.split('|'), hasLength(9));
  });

  test('no route without places', () {
    expect(GoogleMapsRoute.fromPlaces(const []), isNull);
  });
}
