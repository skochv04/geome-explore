import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/app/splash_screen.dart';
import 'package:geome_explore/app/widgets/loading_bar.dart';
import 'package:geome_explore/shared/widgets/app_logo.dart';

void main() {
  testWidgets('shows logo and loading bar while initializing', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SplashScreen(initialize: () => Future<void>.delayed(
            const Duration(seconds: 10),
          )),
    ));

    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.byType(LoadingBar), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('offers a retry when initialization fails', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(MaterialApp(
      home: SplashScreen(initialize: () async {
        attempts++;
        throw Exception('no config');
      }),
    ));

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Try again'), findsOneWidget);
    expect(find.byType(LoadingBar), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(attempts, 2);
    expect(find.text('Try again'), findsOneWidget);
  });
}
