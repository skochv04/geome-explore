import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:geome_explore/features/city/data/city.dart';
import 'package:geome_explore/features/city/data/city_selection.dart';
import 'package:geome_explore/features/profile/data/profile.dart';
import 'package:geome_explore/features/profile/widgets/profile_settings_form.dart';

const _krakow = City(id: 1, name: 'Kraków', country: 'Poland');
const _lviv = City(id: 2, name: 'Lviv', country: 'Ukraine');

Future<void> _pump(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'selected_city_id': 1});
  final selection =
      CitySelection(loadCities: () async => [_krakow, _lviv]);
  await selection.restore();
  addTearDown(selection.dispose);

  tester.view.physicalSize = const Size(390 * 3, 866 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: CitySelectionScope(
        selection: selection,
        child: ProfileSettingsForm(
          profile: Profile(
            id: 'user-1',
            username: 'stas',
            createdAt: DateTime(2026, 11, 16),
          ),
          email: 'user@example.com',
          onLogOut: () {},
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

FilledButton _saveButton(WidgetTester tester) =>
    tester.widget(find.widgetWithText(FilledButton, 'Save'));

void main() {
  testWidgets('shows profile data and current city', (tester) async {
    await _pump(tester);

    expect(find.text('stas'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('Kraków, Poland'), findsOneWidget);
    expect(find.text('Member since 16.11.2026'), findsOneWidget);
  });

  testWidgets('save is enabled only after a change', (tester) async {
    await _pump(tester);
    expect(_saveButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextFormField).first, 'stas_k');
    await tester.pump();
    expect(_saveButton(tester).onPressed, isNotNull);

    await tester.enterText(find.byType(TextFormField).first, 'stas');
    await tester.pump();
    expect(_saveButton(tester).onPressed, isNull);
  });

  testWidgets('validates a too short new password', (tester) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextFormField).at(2), '123');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('At least 6 characters'), findsOneWidget);
  });
}
