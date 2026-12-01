import 'package:flutter/material.dart';

import '../../auth/data/auth_repository.dart';
import '../../auth/screens/login_screen.dart';
import '../data/saved_posts_controller.dart';

/// Saves/unsaves [postId] and shows the result in a snackbar.
/// Guests get a snackbar with a "Log in" action instead.
Future<void> toggleSavedPost(BuildContext context, int postId) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  void show(SnackBar snackBar) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);

  try {
    final saved = await SavedPostsController.instance.toggle(postId);
    show(
      SnackBar(
        content: Text(saved ? 'Saved to your collection.' : 'Removed from saved.'),
        duration: const Duration(seconds: 2),
      ),
    );
  } on NotLoggedInException {
    show(
      SnackBar(
        content: const Text('Log in to save collections.'),
        action: SnackBarAction(
          label: 'Log in',
          onPressed: () => navigator.push(
            MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
          ),
        ),
      ),
    );
  } catch (e) {
    show(SnackBar(content: Text(errorMessage(e))));
  }
}
