import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/posts/data/comments_repository.dart';
import 'package:geome_explore/features/posts/data/post_comment.dart';
import 'package:geome_explore/features/posts/widgets/comments_section.dart';

PostComment _comment(
  int id,
  String author,
  String authorId,
  String text, {
  int? parentId,
  String? replyToName,
  int likes = 0,
  bool liked = false,
}) => PostComment(
  id: id,
  authorId: authorId,
  authorName: author,
  content: text,
  createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  parentId: parentId,
  replyToName: replyToName,
  likeCount: likes,
  likedByMe: liked,
);

class _FakeComments extends CommentsRepository {
  _FakeComments(this.comments);

  List<PostComment> comments;
  final added = <String>[];
  final addedReplies = <(int?, String?)>[];
  final deleted = <int>[];
  final likes = <(int, bool)>[];

  @override
  Future<List<PostComment>> getComments(int postId) async => comments;

  @override
  Future<PostComment> addComment(
    int postId,
    String content, {
    int? parentId,
    String? replyToAuthorId,
  }) async {
    added.add(content);
    addedReplies.add((parentId, replyToAuthorId));
    final mentioned = comments
        .where((item) => item.authorId == replyToAuthorId)
        .firstOrNull;
    return _comment(
      99,
      'stas',
      'me',
      content,
      parentId: parentId,
      replyToName: mentioned?.authorName,
    );
  }

  @override
  Future<void> setLiked(int commentId, bool liked) async =>
      likes.add((commentId, liked));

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
  int? focusCommentId,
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
            focusCommentId: focusCommentId,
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
    expect(find.text('Great walk!', findRichText: true), findsOneWidget);
    expect(
      find.text('Try the bakery too.', findRichText: true),
      findsOneWidget,
    );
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
    expect(find.text('Lovely route', findRichText: true), findsOneWidget);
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
    expect(find.text('Thanks!', findRichText: true), findsNothing);
    expect(find.text('Great walk!', findRichText: true), findsOneWidget);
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

    expect(find.text('Thanks a lot!', findRichText: true), findsOneWidget);
    expect(find.textContaining('edited', findRichText: true), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('replies are grouped under their comment', (tester) async {
    await _pump(
      tester,
      _FakeComments([
        _comment(1, 'diana', 'd', 'Great walk!'),
        _comment(2, 'olek', 'o', 'Agreed', parentId: 1),
        _comment(3, 'ania', 'a', 'How long?', parentId: 1, replyToName: 'olek'),
        _comment(4, 'olek', 'o', 'Try the bakery too.'),
      ]),
    );

    expect(
      find.textContaining('Comments · 4', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('View 2 replies'), findsOneWidget);
    expect(find.text('Agreed', findRichText: true), findsNothing);

    await tester.tap(find.text('View 2 replies'));
    await tester.pumpAndSettle();

    expect(find.text('Agreed', findRichText: true), findsOneWidget);
    expect(find.text('@olek How long?', findRichText: true), findsOneWidget);
    expect(find.text('Hide replies'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Agreed', findRichText: true)).dx,
      greaterThan(
        tester.getTopLeft(find.text('Great walk!', findRichText: true)).dx,
      ),
    );
  });

  testWidgets('a focused reply opens its thread', (tester) async {
    await _pump(
      tester,
      _FakeComments([
        _comment(1, 'diana', 'd', 'Great walk!'),
        _comment(2, 'olek', 'o', 'Agreed', parentId: 1),
      ]),
      focusCommentId: 2,
    );

    expect(find.text('Agreed', findRichText: true), findsOneWidget);
    expect(find.text('Hide replies'), findsOneWidget);
  });

  testWidgets('replying shows the target and mentions reply authors', (
    tester,
  ) async {
    final repository = _FakeComments([
      _comment(1, 'diana', 'd', 'Great walk!'),
      _comment(2, 'olek', 'o', 'Agreed', parentId: 1),
    ]);
    await _pump(tester, repository, userId: 'me');

    await tester.tap(find.text('View 1 reply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply').last);
    await tester.pumpAndSettle();

    expect(find.text('Replying to olek', findRichText: true), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Me too');
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pumpAndSettle();

    expect(repository.addedReplies, [(1, 'o')]);
    expect(find.text('@olek Me too', findRichText: true), findsOneWidget);
    expect(find.text('Replying to olek', findRichText: true), findsNothing);
    expect(find.text('Hide replies'), findsOneWidget);

    await tester.tap(find.text('Reply').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cancel reply'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Replying to', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('likes toggle with the count', (tester) async {
    final repository = _FakeComments([
      _comment(1, 'diana', 'd', 'Great walk!', likes: 2),
    ]);
    await _pump(tester, repository, userId: 'me');

    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byTooltip('Like comment'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(find.byTooltip('Unlike comment'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(repository.likes, [(1, true), (1, false)]);
  });

  testWidgets('guests are sent to log in when they like or reply', (
    tester,
  ) async {
    final repository = _FakeComments([_comment(1, 'diana', 'd', 'Hi')]);
    await _pump(tester, repository);

    await tester.tap(find.byTooltip('Like comment'));
    await tester.pumpAndSettle();

    expect(repository.likes, isEmpty);
    expect(find.text('Hi', findRichText: true), findsNothing);
  });
}
