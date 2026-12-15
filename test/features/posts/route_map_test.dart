import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/explore/data/city_catalog.dart';
import 'package:geome_explore/features/posts/data/post_details.dart';
import 'package:geome_explore/features/posts/widgets/route_map.dart';

PostPlace _step(int id, String name, {double? lat, double? lng}) => PostPlace(
  placeId: id,
  position: id,
  place: CityPlace(
    id: id,
    name: name,
    address: '$name street',
    latitude: lat,
    longitude: lng,
  ),
);

final _places = [
  _step(1, 'Sukiennice', lat: 50.0617, lng: 19.9373),
  _step(2, 'Hidden bench'),
  _step(3, 'Wawel', lat: 50.0540, lng: 19.9354),
];

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390 * 3, 866 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(25), child: child),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  test('stops keep the route numbering and skip places without location', () {
    final stops = RouteStop.fromPlaces(_places);

    expect(stops.map((stop) => stop.number), [1, 3]);
    expect(stops.first.point.latitude, 50.0617);
  });

  test('pins of places standing close together are shifted apart', () {
    final stops = RouteStop.fromPlaces([
      _step(1, 'Rynek', lat: 50.06190, lng: 19.93676),
      _step(2, 'Sukiennice', lat: 50.06171, lng: 19.93735),
      _step(3, 'Wawel', lat: 50.05411, lng: 19.93542),
    ]);

    expect(stops.map((stop) => stop.shift), [0, 16, 0]);
  });

  testWidgets('preview shows numbered pins and a note about missing places', (
    tester,
  ) async {
    await _pump(tester, RouteMapPreview(places: _places));

    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(
      find.text('1 place has no location and is not on the map.'),
      findsOneWidget,
    );
  });

  testWidgets('preview is hidden when no place has a location', (tester) async {
    await _pump(tester, RouteMapPreview(places: [_step(2, 'Hidden bench')]));

    expect(find.byType(FlutterMap), findsNothing);
  });

  testWidgets('full screen map shows the tapped stop', (tester) async {
    await _pump(tester, RouteMapPreview(places: _places));

    await tester.tap(find.byTooltip('Full screen map'));
    await tester.pumpAndSettle();
    expect(find.byType(RouteMapScreen), findsOneWidget);

    await tester.tap(find.text('3'));
    await tester.pump();
    expect(find.text('Wawel'), findsOneWidget);
    expect(find.text('Wawel street'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(RouteMapScreen), findsNothing);
  });
}
