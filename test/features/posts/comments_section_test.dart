import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/posts/data/comments_repository.dart';
import 'package:geome_explore/features/posts/data/post_comment.dart';
import 'package:geome_explore/features/posts/widgets/comments_section.dart';

PostComment _comment(int id, String author, String authorId, String text) =>
    PostComment(
      id: id,
      authorId: authorId,
      authorName: author,
      content: text,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    );

class _FakeComments extends CommentsRepository {
  _FakeComments(this.comments);

  List<PostComment> comments;
  final added = <String>[];
  final deleted = <int>[];

  @override
  Future<List<PostComment>> getComments(int postId) async => comments;

  @override
  Future<PostComment> addComment(int postId, String content) async {
    added.add(content);
    return _comment(99, 'stas', 'me', content);
  }

  @override
  Future<PostComment> updateComment(int commentId, String content) async =>
      PostComment(
        id: commentId,
        authorId: 'me',
        authorName: 'stas',
        content: content,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now(),
      );

  @override
  Future<void> deleteComment(int commentId) async => deleted.add(commentId);
}

Future<void> _pump(
  WidgetTester tester,
  _FakeComments repository, {
  String? userId,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 1200 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: CommentsSection(
            postId: 7,
            currentUserId: () => userId,
            repository: repository,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows comments with authors, time and count', (tester) async {
    await _pump(
      tester,
      _FakeComments([
        _comment(1, 'diana', 'd', 'Great walk!'),
        _comment(2, 'olek', 'o', 'Try the bakery too.'),
      ]),
    );

    expect(
      find.textContaining('Comments · 2', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Great walk!'), findsOneWidget);
    expect(find.text('Try the bakery too.'), findsOneWidget);
    expect(
      find.textContaining('2 h ago', findRichText: true),
      findsNWidgets(2),
    );
  });

  testWidgets('guests are asked to log in instead of a comment field', (
    tester,
  ) async {
    await _pump(tester, _FakeComments([]));

    expect(
      find.text('No comments yet. Be the first to share your thoughts.'),
      findsOneWidget,
    );
    expect(find.text('Log in to comment'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('a logged in user adds a comment', (tester) async {
    final repository = _FakeComments([]);
    await _pump(tester, repository, userId: 'me');

    await tester.enterText(find.byType(TextFormField), '  Lovely route  ');
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();

    expect(repository.added, ['Lovely route']);
    expect(find.text('Lovely route'), findsOneWidget);
    expect(
      find.textContaining('Comments · 1', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('only own comments can be deleted', (tester) async {
    final repository = _FakeComments([
      _comment(1, 'diana', 'd', 'Great walk!'),
      _comment(2, 'stas', 'me', 'Thanks!'),
    ]);
    await _pump(tester, repository, userId: 'me');

    expect(find.byTooltip('Comment options'), findsOneWidget);
    await tester.tap(find.byTooltip('Comment options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.deleted, [2]);
    expect(find.text('Thanks!'), findsNothing);
    expect(find.text('Great walk!'), findsOneWidget);
  });

  testWidgets('own comment can be edited and is marked as edited', (
    tester,
  ) async {
    await _pump(
      tester,
      _FakeComments([_comment(2, 'stas', 'me', 'Thanks!')]),
      userId: 'me',
    );

    await tester.tap(find.byTooltip('Comment options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Thanks a lot!');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Thanks a lot!'), findsOneWidget);
    expect(find.textContaining('edited', findRichText: true), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
