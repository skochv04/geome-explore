import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/city/data/city.dart';
import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/posts/data/post_draft.dart';
import 'package:geome_explore/features/posts/data/post_editor_repository.dart';
import 'package:geome_explore/features/posts/screens/post_editor_screen.dart';

class _FakeRepository extends PostEditorRepository {
  PostDraft? saved;
  int? deleted;

  @override
  Future<List<City>> getCities() async => const [
    City(id: 1, name: 'Kraków', country: 'Poland'),
  ];

  @override
  Future<List<PostCategory>> getCategories() async => const [
    PostCategory(id: 3, name: 'Food'),
    PostCategory(id: 4, name: 'Culture'),
  ];

  @override
  Future<List<CityPlace>> searchPlaces(int cityId, String query) async =>
      const [CityPlace(id: 10, name: 'Plac Nowy', address: 'Plac Nowy 1')];

  @override
  Future<int> save(PostDraft draft) async {
    saved = draft;
    return 42;
  }

  @override
  Future<void> delete(int postId) async => deleted = postId;
}

Future<PostEditorResult? Function()> _pumpEditor(
  WidgetTester tester,
  _FakeRepository repository,
  PostDraft draft,
) async {
  PostEditorResult? result;
  tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<PostEditorResult>(
                MaterialPageRoute(
                  builder: (_) =>
                      PostEditorScreen(draft: draft, repository: repository),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return () => result;
}

void main() {
  test('steps serialize existing and new places', () {
    final existing = DraftStep(
      id: 5,
      place: const CityPlace(id: 10, name: 'Plac Nowy'),
      description: 'Try zapiekanka',
    );
    final created = DraftStep(
      place: const CityPlace(name: 'Hidden bar', address: 'Józefa 1'),
    );

    expect(existing.toJson(), {
      'id': 5,
      'place_id': 10,
      'description': 'Try zapiekanka',
    });
    expect(created.toJson(), {
      'id': null,
      'place_id': null,
      'new_place': {'name': 'Hidden bar', 'address': 'Józefa 1'},
      'description': '',
    });
  });

  testWidgets('shows what is missing before publishing', (tester) async {
    final repository = _FakeRepository();
    await _pumpEditor(tester, repository, PostDraft(cityId: 1));

    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a title'), findsOneWidget);
    expect(find.text('Choose at least one category.'), findsOneWidget);
    expect(repository.saved, isNull);
  });

  testWidgets('creates a collection with a searched place', (tester) async {
    final repository = _FakeRepository();
    final result = await _pumpEditor(tester, repository, PostDraft(cityId: 1));

    expect(find.text('New collection'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Food walk');
    await tester.tap(find.text('Food'));
    await tester.tap(find.text('How long does it take?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2 h').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add place'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'plac');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plac Nowy'));
    await tester.pumpAndSettle();

    expect(find.text('Plac Nowy'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Try zapiekanka');
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();

    final draft = repository.saved!;
    expect(draft.title, 'Food walk');
    expect(draft.categoryIds, {3});
    expect(draft.durationMinutes, 120);
    expect(draft.steps.single.place.id, 10);
    expect(draft.steps.single.description, 'Try zapiekanka');
    expect(result(), (postId: 42, deleted: false));
  });

  testWidgets('edits and deletes an existing collection', (tester) async {
    final repository = _FakeRepository();
    final result = await _pumpEditor(
      tester,
      repository,
      PostDraft(
        postId: 7,
        cityId: 1,
        title: 'Old title',
        durationMinutes: 150,
        categoryIds: {4},
        steps: [
          DraftStep(id: 5, place: const CityPlace(id: 10, name: 'Plac Nowy')),
        ],
      ),
    );

    expect(find.text('Edit collection'), findsOneWidget);
    expect(find.text('Old title'), findsOneWidget);
    expect(find.text('2 h 30 min'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);

    await tester.tap(find.text('Delete collection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.deleted, 7);
    expect(result(), (postId: 7, deleted: true));
  });
}
