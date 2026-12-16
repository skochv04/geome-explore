import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/app/theme/app_theme.dart';
import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/profile/data/profile.dart';
import 'package:geome_explore/features/users/data/user_comment.dart';
import 'package:geome_explore/features/users/data/user_profile_repository.dart';
import 'package:geome_explore/features/users/screens/user_profile_screen.dart';

CityPost _post(int id, {required int saves, required int cityId}) => CityPost(
  id: id,
  title: 'Collection $id',
  durationMinutes: 90,
  createdAt: DateTime(2026, 1, id),
  categoryIds: const [],
  placeNames: const [],
  visibleSaveCount: saves,
  cityId: cityId,
  cityName: cityId == 1 ? 'Kraków' : 'Lviv',
);

class _Repository extends UserProfileRepository {
  _Repository({this.comments = const []});

  final List<UserComment> comments;

  @override
  Future<Profile?> getProfile(String userId) async =>
      Profile(id: userId, username: 'stas', createdAt: DateTime(2026, 11, 1));

  @override
  Future<List<CityPost>> getCollections(String userId) async => [
    _post(1, saves: 2, cityId: 1),
    _post(2, saves: 3, cityId: 2),
  ];

  @override
  Future<List<UserComment>> getComments(String userId) async => comments;
}

Future<void> _pump(WidgetTester tester, _Repository repository) async {
  tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: UserProfileScreen(userId: 'user-1', repository: repository),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the person, their stats and collections by city', (
    tester,
  ) async {
    await _pump(tester, _Repository());

    expect(find.text('stas'), findsOneWidget);
    expect(find.text('collections'), findsOneWidget);
    expect(find.text('saves'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Duration'), findsNothing);
    expect(find.text('Sort by'), findsNothing);
    expect(find.text('Collection 1'), findsOneWidget);
    expect(find.text('Collection 2'), findsOneWidget);

    await tester.tap(find.text('Lviv'));
    await tester.pumpAndSettle();

    expect(find.text('Collection 1'), findsNothing);
    expect(find.text('Collection 2'), findsOneWidget);
  });

  testWidgets('comments tab lists what the person wrote and where', (
    tester,
  ) async {
    await _pump(
      tester,
      _Repository(
        comments: [
          UserComment(
            id: 5,
            postId: 1,
            postTitle: 'Old Town Walk',
            content: 'Loved the bakery!',
            createdAt: DateTime.now().subtract(const Duration(hours: 3)),
            likeCount: 2,
          ),
          UserComment(
            id: 6,
            postId: 2,
            postTitle: 'Kazimierz',
            content: 'Thanks!',
            createdAt: DateTime.now().subtract(const Duration(hours: 1)),
            isReply: true,
          ),
        ],
      ),
    );

    await tester.tap(find.text('Comments'));
    await tester.pumpAndSettle();

    expect(find.text('Collection 1'), findsNothing);
    expect(find.text('Loved the bakery!'), findsOneWidget);
    expect(
      find.textContaining('On Old Town Walk', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Reply on Kazimierz', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('comments tab explains when there are none', (tester) async {
    await _pump(tester, _Repository());

    await tester.tap(find.text('Comments'));
    await tester.pumpAndSettle();

    expect(find.text("stas hasn't commented on anything yet."), findsOneWidget);
  });
}
