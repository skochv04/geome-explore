import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/app/theme/app_theme.dart';
import 'package:geome_explore/features/places/data/place_details.dart';
import 'package:geome_explore/features/places/data/place_repository.dart';
import 'package:geome_explore/features/places/data/place_tip.dart';
import 'package:geome_explore/features/places/screens/place_details_screen.dart';

class _Repository extends PlaceRepository {
  @override
  Future<PlaceDetails?> getPlaceDetails(int placeId) async => PlaceDetails(
    id: placeId,
    name: 'Wawel Royal Castle',
    address: 'Wawel 5, Kraków',
    collections: const [],
    photoUrls: const [],
  );
}

void main() {
  testWidgets('place name is the title and back returns', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      PlaceDetailsScreen(placeId: 3, repository: _Repository()),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Place'), findsNothing);
    expect(find.text('Wawel Royal Castle'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Wawel Royal Castle')).dy,
      greaterThan(tester.getBottomLeft(find.byTooltip('Back')).dy - 4),
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('shows what authors wrote about the place', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PlaceDetailsScreen(placeId: 3, repository: _TipsRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('What people say'), findsOneWidget);
    expect(find.text('Go early, before the tour groups.'), findsOneWidget);
    expect(find.text('in Old Town walk'), findsOneWidget);
    expect(find.text('diana'), findsOneWidget);
  });
}

class _TipsRepository extends PlaceRepository {
  @override
  Future<PlaceDetails?> getPlaceDetails(int placeId) async => PlaceDetails(
    id: placeId,
    name: 'Wawel Royal Castle',
    collections: const [],
    photoUrls: const [],
    tips: const [
      PlaceTip(
        postId: 1,
        postTitle: 'Old Town walk',
        text: 'Go early, before the tour groups.',
        authorId: 'user-1',
        authorName: 'diana',
      ),
    ],
  );
}
