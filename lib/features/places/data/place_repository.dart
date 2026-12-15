import 'package:supabase_flutter/supabase_flutter.dart';

import '../../explore/data/city_catalog.dart';
import 'place_details.dart';
import 'place_tip.dart';

class PlaceRepository {
  PlaceRepository({this.client});

  static final PlaceRepository instance = PlaceRepository();
  static const _limit = 100;
  final SupabaseClient? client;

  SupabaseClient get _db => client ?? Supabase.instance.client;

  Future<PlaceDetails?> getPlaceDetails(int placeId) async {
    final place = await _db
        .from('places')
        .select(
          'id, name, address, latitude, longitude, google_place_id, '
          'city:cities(id, name, country, image_url)',
        )
        .eq('id', placeId)
        .maybeSingle();
    if (place == null) return null;

    final results = await Future.wait<List<Map<String, dynamic>>>([
      _db
          .from('posts')
          .select(
            'id, author_id, title, description, cover_url, duration_minutes, '
            'created_at, save_count, '
            'author:profiles!posts_author_id_fkey(username, avatar_url), '
            'city:cities(id, name, image_url), '
            'matching_places:post_places!inner()',
          )
          .eq('matching_places.place_id', placeId)
          .order('save_count', ascending: false)
          .order('created_at', ascending: false)
          .range(0, _limit - 1),
      _db
          .from('post_places')
          .select(
            'id, description, post_place_photos(url, position), '
            'post:posts!inner(id, title, author_id, '
            'author:profiles!posts_author_id_fkey(username, avatar_url))',
          )
          .eq('place_id', placeId)
          .order('id', ascending: false)
          .range(0, _limit - 1),
    ]);

    final photoUrls = <String>[];
    for (final step in results[1]) {
      final photos = [
        for (final photo in step['post_place_photos'] as List<dynamic>? ?? [])
          photo as Map<String, dynamic>,
      ]..sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
      photoUrls.addAll(photos.map((photo) => photo['url'] as String));
    }

    return PlaceDetails.fromMap(
      place,
      collections: results[0].map(CityPost.fromMap).toList(),
      photoUrls: photoUrls,
      tips: [
        for (final step in results[1])
          if (PlaceTip.fromStepRow(step) case final tip?) tip,
      ],
    );
  }
}
