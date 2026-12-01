import 'package:flutter/material.dart';

import '../../../shared/widgets/app_button.dart';
import '../data/post_details.dart';
import '../data/post_repository.dart';
import '../widgets/post_details_content.dart';

class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({super.key, required this.postId, this.repository});

  final int postId;
  final PostRepository? repository;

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
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: PostDetailsContent(details: snapshot.data!),
          ),
        );
      },
    );
  }
}
