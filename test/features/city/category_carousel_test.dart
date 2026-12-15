import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/city/widgets/category_carousel.dart';
import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/explore/widgets/category_icon.dart';

void main() {
  test('picks an icon from the category name', () {
    expect(categoryIcon('Food & Culture'), Icons.restaurant);
    expect(categoryIcon('Sightseeing'), Icons.account_balance);
    expect(categoryIcon('Street art'), Icons.palette);
    expect(categoryIcon('Party'), Icons.explore);
  });

  testWidgets('cards scroll sideways and report the tapped category', (
    tester,
  ) async {
    PostCategory? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: CategoryCarousel(
              categories: [
                for (var i = 1; i <= 12; i++)
                  PostCategory(id: i, name: 'Category $i'),
              ],
              onSelected: (category) => selected = category,
            ),
          ),
        ),
      ),
    );

    final first = tester.getRect(find.bySemanticsLabel('Category 1'));
    final second = tester.getRect(find.bySemanticsLabel('Category 2'));
    expect(first.size, const Size(107, 71));
    expect(second.left, first.right + 10);
    expect(second.top, first.top);
    expect(find.bySemanticsLabel('Category 12'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(-1000, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Category 12'));

    expect(selected?.id, 12);
  });

  testWidgets('long names fit the card on two lines', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryCarousel(
            categories: const [
              PostCategory(id: 1, name: 'Historic places and museums'),
            ],
            onSelected: (_) {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.account_balance), findsNothing);
    expect(find.byIcon(Icons.museum), findsOneWidget);
  });
}
