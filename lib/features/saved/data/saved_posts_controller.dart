import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/data/auth_repository.dart';
import 'saved_posts_repository.dart';

class NotLoggedInException implements Exception {
  const NotLoggedInException();
}

/// Keeps the ids of posts saved by the current user, so every bookmark
/// button in the app (cards, post details, Saved tab) shows the same state.
class SavedPostsController extends ChangeNotifier {
  SavedPostsController({SavedPostsRepository? repository})
    : _repository = repository ?? SavedPostsRepository.instance;

  static final SavedPostsController instance = SavedPostsController();

  final SavedPostsRepository _repository;
  StreamSubscription<AuthState>? _authSubscription;
  Set<int> _ids = <int>{};
  final Set<int> _pending = <int>{};
  String? _userId;
  bool _loaded = false;

  /// True once the saved ids of the current user have been fetched.
  bool get isLoaded => _loaded;
  bool isSaved(int postId) => _ids.contains(postId);

  /// Starts following login/logout. Call once, after Supabase.initialize.
  void start() {
    try {
      _authSubscription ??= AuthRepository.instance.authStateChanges.listen(
        (_) => _onAuthChanged(),
      );
    } catch (_) {
      // Supabase is not initialized (e.g. in widget tests) -> nothing to follow.
    }
  }

  String? _currentUserId() {
    try {
      return AuthRepository.instance.currentUser?.id;
    } catch (_) {
      // Supabase is not initialized (e.g. in widget tests) -> logged out.
      return null;
    }
  }

  Future<void> _onAuthChanged() async {
    final userId = _currentUserId();
    if (userId == _userId) return;
    _userId = userId;
    _ids = <int>{};
    _loaded = false;
    notifyListeners();
    if (userId != null) await reload();
  }

  Future<void> reload() async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final ids = await _repository.getSavedPostIds(userId);
      if (_userId != userId) return;
      _ids = ids;
      _loaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Could not load saved posts: $e');
    }
  }

  /// Saves or unsaves [postId]. Returns true if the post is saved afterwards.
  /// Throws [NotLoggedInException] for guests and rethrows request errors
  /// (the local state is rolled back then).
  Future<bool> toggle(int postId) async {
    final userId = _currentUserId();
    if (userId == null) throw const NotLoggedInException();
    if (_pending.contains(postId)) return isSaved(postId);

    final save = !isSaved(postId);
    _pending.add(postId);
    save ? _ids.add(postId) : _ids.remove(postId);
    notifyListeners();
    try {
      if (save) {
        await _repository.save(userId, postId);
      } else {
        await _repository.unsave(userId, postId);
      }
      return save;
    } catch (_) {
      save ? _ids.remove(postId) : _ids.add(postId);
      rethrow;
    } finally {
      _pending.remove(postId);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
