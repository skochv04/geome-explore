import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/city/data/city.dart';
import 'package:geome_explore/features/city/widgets/city_hero.dart';
import 'package:geome_explore/features/city/widgets/time_picks.dart';
import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/explore/data/explore_filter.dart';
import 'package:geome_explore/features/explore/data/explore_repository.dart';

const _city = City(id: 5, name: 'Kraków', country: 'Poland');

CityPost _post(int id, String title, int minutes) => CityPost(
  id: id,
  title: title,
  durationMinutes: minutes,
  createdAt: DateTime(2026),
  categoryIds: const [],
  placeNames: const [],
  visibleSaveCount: null,
  authorName: 'diana',
);

class _Repository extends ExploreRepository {
  final requested = <int?>[];

  @override
  Future<CatalogPage<CityPost>> getPosts(
    int cityId, {
    ExploreFilter filter = const ExploreFilter(),
    int offset = 0,
  }) async {
    requested.add(filter.maxDuration);
    final all = [
      _post(1, 'Old Town Walk', 180),
      _post(2, 'Kazimierz Food', 120),
      _post(3, 'Day in Nowa Huta', 420),
    ];
    return CatalogPage(
      items: [
        for (final post in all)
          if (post.durationMinutes <= (filter.maxDuration ?? 9999)) post,
      ],
      hasMore: false,
    );
  }
}

void main() {
  testWidgets('time options show the collections that fit', (tester) async {
    final repository = _Repository();
    int? seeAll;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TimePicks(
              city: _city,
              repository: repository,
              onSeeAll: (minutes) => seeAll = minutes,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('How much time do you have?'), findsOneWidget);
    for (final label in ['1 h', 'Half day', 'Full day']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Kazimierz Food'), findsOneWidget);
    expect(find.text('Old Town Walk'), findsNothing);

    await tester.tap(find.text('Full day'));
    await tester.pumpAndSettle();
    expect(find.text('Old Town Walk'), findsOneWidget);
    expect(find.text('Day in Nowa Huta'), findsOneWidget);

    await tester.tap(find.text('2 h').first);
    await tester.pumpAndSettle();
    expect(repository.requested, [120, 1440]);

    await tester.tap(find.text('See all'));
    expect(seeAll, 120);
  });

  testWidgets('city name sits on the photo with a change button', (
    tester,
  ) async {
    var changed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CityHero(
            city: _city,
            onChangeCity: () => changed = true,
            search: const TextField(),
          ),
        ),
      ),
    );

    expect(find.text('Kraków'), findsOneWidget);
    expect(find.text('Poland'), findsOneWidget);
    await tester.tap(find.byTooltip('Change city'));
    expect(changed, isTrue);
  });
}
