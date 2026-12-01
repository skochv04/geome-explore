import 'package:supabase_flutter/supabase_flutter.dart';

import '../../city/data/city.dart';
import '../../city/data/city_repository.dart';
import '../../explore/data/city_catalog.dart';
import 'post_draft.dart';

class PostEditorRepository {
  PostEditorRepository({this.client});

  static final PostEditorRepository instance = PostEditorRepository();
  final SupabaseClient? client;

  SupabaseClient get _db => client ?? Supabase.instance.client;

  Future<int> save(PostDraft draft) async {
    final id = await _db.rpc(
      'save_post',
      params: {
        'p_post_id': draft.postId,
        'p_city_id': draft.cityId,
        'p_title': draft.title,
        'p_description': draft.description,
        'p_duration_minutes': draft.durationMinutes,
        'p_category_ids': draft.categoryIds.toList(),
        'p_steps': [for (final step in draft.steps) step.toJson()],
      },
    );
    return id as int;
  }

  Future<void> delete(int postId) async {
    await _db.rpc('delete_post', params: {'p_post_id': postId});
  }

  Future<List<City>> getCities() => CityRepository.instance.getCities();

  Future<List<PostCategory>> getCategories() async {
    final rows = await _db
        .from('categories')
        .select('id, name')
        .order('name', ascending: true)
        .range(0, 199);
    return rows.map(PostCategory.fromMap).toList();
  }

  Future<List<CityPlace>> searchPlaces(int cityId, String query) async {
    final search = query.trim();
    if (search.isEmpty) return [];
    final pattern =
        '%${search.replaceAll('\\', '\\\\').replaceAll('%', '\\%').replaceAll('_', '\\_')}%';
    final literal =
        '"${pattern.replaceAll('\\', '\\\\').replaceAll('"', '\\"')}"';
    final rows = await _db
        .from('places')
        .select('id, name, address')
        .eq('city_id', cityId)
        .or('name.ilike.$literal,address.ilike.$literal')
        .order('name', ascending: true)
        .range(0, 29);
    return rows.map(CityPlace.fromMap).toList();
  }

  Future<List<CityPost>> getMyPosts() async {
    final user = _db.auth.currentUser;
    if (user == null) return [];
    final rows = await _db
        .from('posts')
        .select(
          'id, title, description, cover_url, duration_minutes, created_at, '
          'author:profiles!posts_author_id_fkey(username, avatar_url), '
          'city:cities(image_url)',
        )
        .eq('author_id', user.id)
        .order('created_at', ascending: false)
        .range(0, 199);
    return rows.map(CityPost.fromMap).toList();
  }
}
