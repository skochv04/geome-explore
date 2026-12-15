import 'package:supabase_flutter/supabase_flutter.dart';

import 'post_comment.dart';

class CommentsRepository {
  CommentsRepository({this.client});

  static final CommentsRepository instance = CommentsRepository();
  static const maxLength = 1000;
  static const _columns =
      'id, author_id, content, created_at, updated_at, '
      'author:profiles!post_comments_author_id_fkey(username, avatar_url)';

  final SupabaseClient? client;

  SupabaseClient get _db => client ?? Supabase.instance.client;

  Future<List<PostComment>> getComments(int postId) async {
    final rows = await _db
        .from('post_comments')
        .select(_columns)
        .eq('post_id', postId)
        .order('created_at', ascending: true)
        .order('id', ascending: true)
        .range(0, 199);
    return rows.map(PostComment.fromMap).toList();
  }

  Future<PostComment> addComment(int postId, String content) async {
    final row = await _db
        .from('post_comments')
        .insert({'post_id': postId, 'content': content.trim()})
        .select(_columns)
        .single();
    return PostComment.fromMap(row);
  }

  Future<PostComment> updateComment(int commentId, String content) async {
    final row = await _db
        .from('post_comments')
        .update({'content': content.trim()})
        .eq('id', commentId)
        .select(_columns)
        .single();
    return PostComment.fromMap(row);
  }

  Future<void> deleteComment(int commentId) async {
    await _db.from('post_comments').delete().eq('id', commentId);
  }
}
