import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/explore/widgets/post_card.dart';
import 'package:geome_explore/features/explore/widgets/post_grid.dart';
import 'package:geome_explore/shared/formatting.dart';
import 'package:geome_explore/shared/widgets/user_avatar.dart';

CityPost _post(int id, {String? author, int minutes = 150}) => CityPost(
  id: id,
  title: 'Collection $id',
  durationMinutes: minutes,
  createdAt: DateTime(2026),
  categoryIds: const [],
  placeNames: const [],
  visibleSaveCount: null,
  authorName: author,
);

class _Observer extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => pushes++;
}

void main() {
  test('formats durations', () {
    expect(formatDuration(45), '45 min');
    expect(formatDuration(120), '2 h');
    expect(formatDuration(150), '2 h 30 min');
  });

  test('formats counts', () {
    expect(formatCount(7), '7');
    expect(formatCount(999), '999');
    expect(formatCount(1234), '1.2K');
    expect(formatCount(12500), '12K');
    expect(formatCount(2300000), '2.3M');
  });

  testWidgets('shows title, duration and author', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 165,
            child: PostCard(post: _post(1, author: 'stas')),
          ),
        ),
      ),
    );

    expect(find.text('Collection 1'), findsOneWidget);
    expect(find.text('2 h 30 min'), findsOneWidget);
    expect(find.text('stas'), findsOneWidget);

    final title = tester.getRect(find.text('Collection 1'));
    final author = tester.getRect(find.text('stas'));
    expect(author.top - title.bottom, lessThanOrEqualTo(4));
    expect(find.byType(UserAvatar), findsOneWidget);
  });

  testWidgets('avatar sits on the duration line; save does not open post', (
    tester,
  ) async {
    final observer = _Observer();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        home: Scaffold(
          body: SizedBox(
            width: 165,
            child: PostCard(post: _post(1, author: 'stas')),
          ),
        ),
      ),
    );
    final pushes = observer.pushes;

    final avatar = tester.getRect(find.byType(UserAvatar));
    final badge = tester.getRect(find.text('2 h 30 min'));
    expect(avatar.center.dy, moreOrLessEquals(badge.center.dy, epsilon: 1));

    await tester.tap(find.bySemanticsLabel('Save collection'));
    await tester.pump();
    expect(find.text('Log in to save collections.'), findsOne);
    expect(observer.pushes, pushes);
  });

  testWidgets('hides the avatar when the author is unknown', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 165, child: PostCard(post: _post(1))),
        ),
      ),
    );

    expect(find.byType(UserAvatar), findsNothing);
  });

  testWidgets('grid places two cards per row', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 340,
            child: PostGrid(posts: [for (var i = 1; i <= 3; i++) _post(i)]),
          ),
        ),
      ),
    );

    final first = tester.getRect(find.byType(PostCard).at(0));
    final second = tester.getRect(find.byType(PostCard).at(1));
    final third = tester.getRect(find.byType(PostCard).at(2));

    expect(first.width, 164);
    expect(second.top, first.top);
    expect(second.left, greaterThan(first.right));
    expect(third.top, greaterThan(first.bottom));
    expect(third.left, first.left);
  });
}
