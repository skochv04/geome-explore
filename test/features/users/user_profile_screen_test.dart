import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/app/theme/app_theme.dart';
import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/profile/data/profile.dart';
import 'package:geome_explore/features/users/data/user_profile_repository.dart';
import 'package:geome_explore/features/users/screens/user_profile_screen.dart';

CityPost _post(int id, {required int minutes, required int saves}) => CityPost(
  id: id,
  title: 'Collection $id',
  durationMinutes: minutes,
  createdAt: DateTime(2026, 1, id),
  categoryIds: const [],
  placeNames: const [],
  visibleSaveCount: saves,
  cityId: 1,
  cityName: 'Kraków',
);

class _Repository extends UserProfileRepository {
  @override
  Future<Profile?> getProfile(String userId) async =>
      Profile(id: userId, username: 'stas', createdAt: DateTime(2026, 11, 1));

  @override
  Future<List<CityPost>> getCollections(String userId) async => [
    _post(1, minutes: 90, saves: 2),
    _post(2, minutes: 600, saves: 3),
  ];

  @override
  Future<List<PostCategory>> getCategories() async => const [];
}

void main() {
  testWidgets('shows the person, their stats and filters collections', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: UserProfileScreen(userId: 'user-1', repository: _Repository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('stas'), findsOneWidget);
    expect(find.text('collections'), findsOneWidget);
    expect(find.text('saves'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Collection 1'), findsOneWidget);
    expect(find.text('Collection 2'), findsOneWidget);

    await tester.tap(find.text('Any'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Up to 2 h').last);
    await tester.pumpAndSettle();

    expect(find.text('Collection 1'), findsOneWidget);
    expect(find.text('Collection 2'), findsNothing);
  });
}
