import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/app/explore_link.dart';
import 'package:geome_explore/features/city/data/city.dart';
import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/explore/widgets/post_card.dart';
import 'package:geome_explore/features/posts/data/comments_repository.dart';
import 'package:geome_explore/features/posts/data/post_comment.dart';
import 'package:geome_explore/features/posts/data/post_details.dart';
import 'package:geome_explore/features/posts/data/post_repository.dart';
import 'package:geome_explore/features/posts/screens/post_details_screen.dart';
import 'package:geome_explore/shared/widgets/network_photo.dart';
import 'package:geome_explore/shared/widgets/photo_gallery_screen.dart';

class _NoComments extends CommentsRepository {
  @override
  Future<List<PostComment>> getComments(int postId) async => [];
}

class _SomeComments extends CommentsRepository {
  @override
  Future<List<PostComment>> getComments(int postId) async => [
    for (var i = 1; i <= 2; i++)
      PostComment(
        id: i,
        authorId: 'u$i',
        authorName: 'user$i',
        content: 'Comment $i',
        createdAt: DateTime(2026),
      ),
  ];
}

class _Repository extends PostRepository {
  _Repository(this.load);

  final Future<PostDetails?> Function(int) load;

  @override
  Future<PostDetails?> getPostDetails(int postId) => load(postId);
}

class _Observer extends NavigatorObserver {
  Route<dynamic>? lastRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastRoute = route;
  }
}

void main() {
  final post = CityPost(
    id: 7,
    title: 'Collection title',
    durationMinutes: 120,
    createdAt: DateTime(2026),
    categoryIds: [],
    placeNames: [],
    visibleSaveCount: null,
  );
  final details = PostDetails(post: post, categories: [], places: []);

  testWidgets('shows loading and empty related content with safe fallbacks', (
    tester,
  ) async {
    final result = Completer<PostDetails?>();
    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _NoComments(),
          repository: _Repository((_) => result.future),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    result.complete(details);
    await tester.pumpAndSettle();
    expect(find.text('Collection title'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No places available in this collection.'),
      250,
    );
    expect(
      find.text('No places available in this collection.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows author, date, route steps, photos and notes', (
    tester,
  ) async {
    final rich = PostDetails(
      post: CityPost(
        id: 7,
        title: 'Collection title',
        description: 'A slow walk through the old town.',
        durationMinutes: 150,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        categoryIds: const [],
        placeNames: const [],
        visibleSaveCount: null,
      ),
      city: const City(id: 1, name: 'Kraków', country: 'Poland'),
      authorUsername: 'diana',
      updatedAt: DateTime.now(),
      categories: const [PostCategory(id: 1, name: 'Food')],
      places: const [
        PostPlace(
          placeId: 1,
          position: 0,
          place: CityPlace(name: 'Market Square', address: 'Rynek Główny'),
          description: 'Start with coffee here.',
          photoUrls: ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
        ),
        PostPlace(placeId: 2, position: 1, place: CityPlace(name: 'Wawel')),
      ],
    );
    tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _NoComments(),
          repository: _Repository((_) async => rich),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('diana'), findsOneWidget);
    expect(find.text('Kraków · 3 days ago · edited'), findsOneWidget);
    expect(find.text('2 h 30 min'), findsOneWidget);
    expect(find.text('2 places'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('A slow walk through the old town.'), findsOneWidget);
    expect(find.text('Market Square'), findsOneWidget);
    expect(find.text('Rynek Główny'), findsOneWidget);
    expect(find.text('Start with coffee here.'), findsOneWidget);
    expect(find.text('Wawel'), findsOneWidget);
    expect(find.text('Build route'), findsOneWidget);
    expect(find.text('Google Maps'), findsOneWidget);
    for (final url in [
      'https://example.com/1.jpg',
      'https://example.com/2.jpg',
    ]) {
      expect(
        find.byWidgetPredicate(
          (widget) => widget is NetworkPhoto && widget.urls.contains(url),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('tapping a step photo opens it full screen', (tester) async {
    final withPhotos = PostDetails(
      post: post,
      categories: const [],
      places: const [
        PostPlace(
          id: 11,
          placeId: 1,
          position: 0,
          place: CityPlace(name: 'Market Square'),
          photoUrls: ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
        ),
      ],
    );
    tester.view.physicalSize = const Size(390 * 3, 1600 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _NoComments(),
          repository: _Repository((_) async => withPhotos),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Open photo 1 of 2'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoGalleryScreen), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoGalleryScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('author sees edit instead of save', (tester) async {
    final own = PostDetails(
      post: post,
      categories: const [],
      places: const [],
      authorId: 'user-1',
    );
    for (final (userId, visible) in [('user-1', true), ('user-2', false)]) {
      await tester.pumpWidget(
        MaterialApp(
          home: PostDetailsScreen(
            key: ValueKey(userId),
            postId: 7,
            commentsRepository: _NoComments(),
            repository: _Repository((_) async => own),
            currentUserId: () => userId,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Edit'), visible ? findsOneWidget : findsNothing);
      expect(
        find.bySemanticsLabel('Save collection'),
        visible ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('comment area stays above the system navigation bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 866 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(bottom: 48 * 3);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48 * 3);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _NoComments(),
          repository: _Repository(
            (_) async => PostDetails(
              post: post,
              categories: const [],
              places: [
                for (var i = 1; i <= 8; i++)
                  PostPlace(
                    placeId: i,
                    position: i,
                    place: CityPlace(name: 'Place $i'),
                    description: 'A longer note about place $i. ' * 4,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Log in to comment'), 300);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();

    final button = tester.getRect(find.text('Log in to comment'));
    expect(button.bottom, lessThanOrEqualTo(866 - 48));
  });

  testWidgets('shows save and comment counts, hiding zeros', (tester) async {
    final popular = PostDetails(
      post: CityPost(
        id: 7,
        title: 'Collection title',
        durationMinutes: 60,
        createdAt: DateTime(2026),
        categoryIds: const [],
        placeNames: const [],
        visibleSaveCount: 12,
      ),
      categories: const [],
      places: const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _SomeComments(),
          repository: _Repository((_) async => popular),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Save collection'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          key: const ValueKey('own'),
          postId: 7,
          currentUserId: () => 'user-1',
          commentsRepository: _NoComments(),
          repository: _Repository(
            (_) async => PostDetails(
              post: popular.post,
              categories: const [],
              places: const [],
              authorId: 'user-1',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Saved by 12 people'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          key: const ValueKey('empty'),
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _NoComments(),
          repository: _Repository((_) async => details),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0'), findsNothing);
    expect(find.bySemanticsLabel('Save collection'), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsNothing);
  });

  testWidgets('failed loading can be retried', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _NoComments(),
          repository: _Repository((_) async {
            if (calls++ == 0) throw StateError('Offline');
            return details;
          }),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Collection title'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('shows unavailable state for a missing post', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PostDetailsScreen(
          postId: 7,
          currentUserId: () => null,
          commentsRepository: _NoComments(),
          repository: _Repository((_) async => null),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Collection not found or unavailable.'), findsOneWidget);
  });

  testWidgets('tapping a shared post card pushes details with the post ID', (
    tester,
  ) async {
    final observer = _Observer();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        home: Scaffold(body: PostCard(post: post)),
      ),
    );
    await tester.tap(find.text('Collection title'));
    final route = observer.lastRoute! as MaterialPageRoute<void>;
    final screen = route.builder(
      tester.element(find.byType(PostCard)),
    ) as PostDetailsScreen;
    expect(screen.postId, 7);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('category chip opens Explore filtered by the category', (
    tester,
  ) async {
    final withCategory = PostDetails(
      post: post,
      categories: const [PostCategory(id: 2, name: 'Food & Culture')],
      places: const [],
      city: const City(id: 5, name: 'Kraków', country: 'Poland'),
    );
    ExploreRequest? request;
    void listener() => request = ExploreLink.instance.take();
    ExploreLink.instance.addListener(listener);
    addTearDown(() => ExploreLink.instance.removeListener(listener));

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PostDetailsScreen(
                    postId: 7,
                    currentUserId: () => null,
                    commentsRepository: _NoComments(),
                    repository: _Repository((_) async => withCategory),
                  ),
                ),
              ),
              child: const Text('Home'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.restaurant), findsOneWidget);
    await tester.ensureVisible(find.text('Food & Culture'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food & Culture'));
    await tester.pumpAndSettle();

    expect(request?.filter.categoryId, 2);
    expect(request?.cityId, 5);
    expect(find.text('Home'), findsOneWidget);
    expect(find.byType(PostDetailsScreen), findsNothing);
  });
}
