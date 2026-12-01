import 'package:supabase_flutter/supabase_flutter.dart';

class SavedPostsRepository {
  SavedPostsRepository({this.client});

  static final SavedPostsRepository instance = SavedPostsRepository();
  static const _batchSize = 500;
  final SupabaseClient? client;

  SupabaseClient get _db => client ?? Supabase.instance.client;

  /// Ids of all posts saved by [userId].
  Future<Set<int>> getSavedPostIds(String userId) async {
    final ids = <int>{};
    var offset = 0;
    while (true) {
      final rows = await _db
          .from('saved_posts')
          .select('post_id')
          .eq('user_id', userId)
          .order('post_id', ascending: true)
          .range(offset, offset + _batchSize - 1);
      ids.addAll(rows.map((row) => row['post_id'] as int));
      offset += rows.length;
      if (rows.length < _batchSize) return ids;
    }
  }

  Future<void> save(String userId, int postId) async {
    await _db.from('saved_posts').insert({
      'user_id': userId,
      'post_id': postId,
    });
  }

  Future<void> unsave(String userId, int postId) async {
    await _db
        .from('saved_posts')
        .delete()
        .eq('user_id', userId)
        .eq('post_id', postId);
  }
}
