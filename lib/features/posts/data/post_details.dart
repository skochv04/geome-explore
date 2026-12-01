import '../../city/data/city.dart';
import '../../explore/data/city_catalog.dart';

class PostPlace {
  const PostPlace({
    required this.placeId,
    required this.position,
    this.id,
    this.place,
    this.description,
    this.photoUrls = const [],
  });

  final int? id;
  final int placeId;
  final int position;
  final CityPlace? place;
  final String? description;
  final List<String> photoUrls;

  factory PostPlace.fromMap(Map<String, dynamic> map) {
    final photos = [
      for (final row in map['post_place_photos'] as List<dynamic>? ?? [])
        row as Map<String, dynamic>,
    ]..sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
    return PostPlace(
      id: map['id'] as int?,
      placeId: map['place_id'] as int,
      position: map['position'] as int,
      description: map['description'] as String?,
      place: map['places'] == null
          ? null
          : CityPlace.fromMap(map['places'] as Map<String, dynamic>),
      photoUrls: [for (final photo in photos) photo['url'] as String],
    );
  }
}

class PostDetails {
  const PostDetails({
    required this.post,
    required this.categories,
    required this.places,
    this.city,
    this.authorId,
    this.authorUsername,
    this.authorAvatarUrl,
    this.updatedAt,
  });

  final CityPost post;
  final City? city;
  final String? authorId;
  final String? authorUsername;
  final String? authorAvatarUrl;
  final DateTime? updatedAt;
  final List<PostCategory> categories;
  final List<PostPlace> places;

  bool get isEdited =>
      updatedAt != null &&
      updatedAt!.difference(post.createdAt) > const Duration(minutes: 1);
}
