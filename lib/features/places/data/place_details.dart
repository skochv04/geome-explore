import '../../city/data/city.dart';
import '../../explore/data/city_catalog.dart';
import 'place_tip.dart';

class PlaceDetails {
  const PlaceDetails({
    required this.id,
    required this.name,
    required this.collections,
    required this.photoUrls,
    this.tips = const [],
    this.address,
    this.latitude,
    this.longitude,
    this.googlePlaceId,
    this.city,
  });

  final int id;
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? googlePlaceId;
  final City? city;
  final List<CityPost> collections;
  final List<String> photoUrls;
  final List<PlaceTip> tips;

  static double? _coordinate(Object? value) => switch (value) {
    num number => number.toDouble(),
    String text => double.tryParse(text),
    _ => null,
  };

  factory PlaceDetails.fromMap(
    Map<String, dynamic> map, {
    required List<CityPost> collections,
    required List<String> photoUrls,
    List<PlaceTip> tips = const [],
  }) => PlaceDetails(
    id: map['id'] as int,
    name: map['name'] as String,
    address: map['address'] as String?,
    latitude: _coordinate(map['latitude']),
    longitude: _coordinate(map['longitude']),
    googlePlaceId: map['google_place_id'] as String?,
    city: map['city'] == null
        ? null
        : City.fromMap(map['city'] as Map<String, dynamic>),
    collections: collections,
    photoUrls: photoUrls,
    tips: tips,
  );

  Uri get mapsUri {
    final query = latitude != null && longitude != null
        ? '$latitude,$longitude'
        : [name, address, city?.name]
              .whereType<String>()
              .where((part) => part.trim().isNotEmpty)
              .join(', ');
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
      if (googlePlaceId != null && googlePlaceId!.trim().isNotEmpty)
        'query_place_id': googlePlaceId!,
    });
  }
}
