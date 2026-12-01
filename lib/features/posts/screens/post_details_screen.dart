import 'package:flutter/material.dart';

import '../../../shared/widgets/app_button.dart';
import '../../auth/data/auth_repository.dart';
import '../data/post_details.dart';
import '../data/post_draft.dart';
import '../data/post_repository.dart';
import '../widgets/post_details_content.dart';
import 'post_editor_screen.dart';

class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({
    super.key,
    required this.postId,
    this.repository,
    this.currentUserId,
  });

  final int postId;
  final PostRepository? repository;
  final String? Function()? currentUserId;

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  late Future<PostDetails?> _future = _load();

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
    setState(() => _future = _load());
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
            bottom: false,
            child: PostDetailsContent(
              details: details,
              onEdit: canEdit ? () => _edit(details) : null,
            ),
          ),
        );
      },
    );
  }
}
