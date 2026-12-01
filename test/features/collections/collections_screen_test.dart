import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/collections/data/collections_repository.dart';
import 'package:geome_explore/features/collections/screens/collections_screen.dart';
import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/explore/widgets/post_card.dart';

CityPost _post(int id, {int cityId = 1, String cityName = 'Kraków'}) =>
    CityPost(
      id: id,
      title: 'Collection $id',
      durationMinutes: 60,
      createdAt: DateTime(2026, 11, id),
      categoryIds: const [],
      placeNames: const [],
      visibleSaveCount: null,
      cityId: cityId,
      cityName: cityName,
    );

class _FakeRepository extends CollectionsRepository {
  _FakeRepository({required this.mine, required this.saved});

  final List<CityPost> mine;
  final List<CityPost> saved;

  @override
  Future<List<CityPost>> getMyPosts() async => mine;

  @override
  Future<List<CityPost>> getSavedPosts() async => saved;
}

Future<void> _pump(
  WidgetTester tester,
  _FakeRepository repository, {
  VoidCallback? onExplore,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: CollectionsScreen(repository: repository, onExplore: onExplore),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows own collections first', (tester) async {
    await _pump(
      tester,
      _FakeRepository(mine: [_post(1), _post(2)], saved: [_post(3)]),
    );

    expect(find.text('My collections'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byType(PostCard), findsNWidgets(2));
    expect(find.text('Collection 1'), findsOneWidget);
  });

  testWidgets('switches to saved collections', (tester) async {
    await _pump(tester, _FakeRepository(mine: [_post(1)], saved: [_post(3)]));

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.byType(PostCard), findsOneWidget);
    expect(find.text('Collection 3'), findsOneWidget);
  });

  testWidgets('empty saved list points to Explore', (tester) async {
    var explored = false;
    await _pump(
      tester,
      _FakeRepository(mine: [_post(1)], saved: const []),
      onExplore: () => explored = true,
    );

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(
      find.text('Save collections you like to find them here.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Explore collections'));
    expect(explored, isTrue);
  });

  testWidgets('filters by city when posts come from several', (tester) async {
    await _pump(
      tester,
      _FakeRepository(
        mine: [
          _post(1),
          _post(2, cityId: 2, cityName: 'Lviv'),
        ],
        saved: const [],
      ),
    );

    expect(find.byType(PostCard), findsNWidgets(2));
    await tester.tap(find.text('Lviv'));
    await tester.pumpAndSettle();
    expect(find.byType(PostCard), findsOneWidget);
    expect(find.text('Collection 2'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.byType(PostCard), findsNWidgets(2));
  });
}
