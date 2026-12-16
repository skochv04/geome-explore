import 'package:flutter/material.dart';

import '../../../app/explore_link.dart';
import '../../../shared/widgets/app_button.dart';
import '../../auth/data/auth_repository.dart';
import '../../explore/data/explore_filter.dart';
import '../../saved/data/saved_posts_controller.dart';
import '../data/comments_repository.dart';
import '../data/post_details.dart';
import '../data/post_draft.dart';
import '../data/post_repository.dart';
import '../widgets/comments_section.dart';
import '../widgets/post_details_content.dart';
import 'post_editor_screen.dart';

class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({
    super.key,
    required this.postId,
    this.repository,
    this.commentsRepository,
    this.currentUserId,
    this.focusCommentId,
  });

  final int postId;
  final int? focusCommentId;
  final PostRepository? repository;
  final CommentsRepository? commentsRepository;
  final String? Function()? currentUserId;

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  late Future<PostDetails?> _future = _load();
  final _commentsKey = GlobalKey();
  final _saved = SavedPostsController.instance;
  int _commentCount = 0;
  bool? _savedAtLoad;

  int _saveCount(PostDetails details) {
    final base = details.post.visibleSaveCount ?? 0;
    final postId = details.post.id;
    if (_saved.isLoaded) _savedAtLoad ??= _saved.isSaved(postId);
    final savedAtLoad = _savedAtLoad;
    if (savedAtLoad == null) return base;
    final now = _saved.isSaved(postId) ? 1 : 0;
    return base + now - (savedAtLoad ? 1 : 0);
  }

  void _exploreCategory(int categoryId, int? cityId) {
    ExploreLink.instance.open(
      ExploreFilter(categoryId: categoryId),
      cityId: cityId,
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showComments() {
    final target = _commentsKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<PostDetails?> _load() => (widget.repository ?? PostRepository.instance)
      .getPostDetails(widget.postId);

  @override
  void didUpdateWidget(PostDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.postId != widget.postId ||
        oldWidget.repository != widget.repository) {
      _future = _load();
    }
  }

  String? _readCurrentUserId() =>
      (widget.currentUserId ?? () => AuthRepository.instance.currentUser?.id)();

  Future<void> _edit(PostDetails details) async {
    final result = await PostEditorScreen.open(
      context,
      PostDraft.fromDetails(details),
    );
    if (result == null || !mounted) return;
    if (result.deleted) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _savedAtLoad = null;
      _future = _load();
    });
  }

  Widget _message(Widget child) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PostDetails?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _message(const CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _message(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Could not load this collection. Please try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Try again',
                  onPressed: () => setState(() {
                    _future = _load();
                  }),
                ),
              ],
            ),
          );
        }
        if (snapshot.data == null) {
          return _message(
            const Text(
              'Collection not found or unavailable.',
              textAlign: TextAlign.center,
            ),
          );
        }
        final details = snapshot.data!;
        final authorId = details.authorId;
        final canEdit = authorId != null && authorId == _readCurrentUserId();
        return Scaffold(
          body: SafeArea(
            child: ListenableBuilder(
              listenable: _saved,
              builder: (context, _) => PostDetailsContent(
                details: details,
                onEdit: canEdit ? () => _edit(details) : null,
                saveCount: _saveCount(details),
                commentCount: _commentCount,
                onCommentsTap: _showComments,
                onCategoryTap: (category) =>
                    _exploreCategory(category.id, details.city?.id),
                footer: CommentsSection(
                  key: _commentsKey,
                  postId: details.post.id,
                  focusCommentId: widget.focusCommentId,
                  currentUserId: _readCurrentUserId,
                  repository: widget.commentsRepository,
                  onCountChanged: (count) =>
                      setState(() => _commentCount = count),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
