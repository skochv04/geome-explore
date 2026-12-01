import 'package:supabase_flutter/supabase_flutter.dart';

import '../../explore/data/city_catalog.dart';

class CollectionsRepository {
  CollectionsRepository({this.client});

  static final CollectionsRepository instance = CollectionsRepository();
  static const _postColumns =
      'id, author_id, title, description, cover_url, duration_minutes, '
      'created_at, '
      'author:profiles!posts_author_id_fkey(username, avatar_url), '
      'city:cities(id, name, image_url)';

  final SupabaseClient? client;

  SupabaseClient get _db => client ?? Supabase.instance.client;

  Future<List<CityPost>> getMyPosts() async {
    final user = _db.auth.currentUser;
    if (user == null) return [];
    final rows = await _db
        .from('posts')
        .select(_postColumns)
        .eq('author_id', user.id)
        .order('created_at', ascending: false)
        .range(0, 199);
    return rows.map(CityPost.fromMap).toList();
  }

  Future<List<CityPost>> getSavedPosts() async {
    final user = _db.auth.currentUser;
    if (user == null) return [];
    final rows = await _db
        .from('saved_posts')
        .select('post:posts($_postColumns)')
        .eq('user_id', user.id)
        .range(0, 199);
    final posts = [
      for (final row in rows)
        if (row['post'] != null)
          CityPost.fromMap(row['post'] as Map<String, dynamic>),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return posts;
  }
}
