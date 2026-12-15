import 'package:supabase_flutter/supabase_flutter.dart';

import '../../explore/data/city_catalog.dart';
import '../../posts/data/post_editor_repository.dart';
import '../../profile/data/profile.dart';

class UserProfileRepository {
  UserProfileRepository({this.client});

  static final UserProfileRepository instance = UserProfileRepository();
  static const _limit = 200;
  final SupabaseClient? client;

  SupabaseClient get _db => client ?? Supabase.instance.client;

  Future<Profile?> getProfile(String userId) async {
    final row = await _db
        .from('profiles')
        .select('id, username, avatar_url, created_at')
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : Profile.fromMap(row);
  }

  Future<List<CityPost>> getCollections(String userId) async {
    final rows = await _db
        .from('posts')
        .select(
          'id, author_id, title, description, cover_url, duration_minutes, '
          'created_at, save_count, '
          'author:profiles!posts_author_id_fkey(username, avatar_url), '
          'city:cities(id, name, image_url), '
          'post_categories(category_id)',
        )
        .eq('author_id', userId)
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(0, _limit - 1);
    return rows.map(CityPost.fromMap).toList();
  }

  Future<List<PostCategory>> getCategories() =>
      PostEditorRepository.instance.getCategories();
}
