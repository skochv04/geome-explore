import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:geome_explore/features/auth/screens/login_screen.dart';
import 'package:geome_explore/features/auth/screens/register_screen.dart';
import 'package:geome_explore/features/auth/screens/welcome_screen.dart';
import 'package:geome_explore/features/auth/widgets/social_auth_button.dart';

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(390 * 3, 866 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: home));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('welcome screen opens sign up and log in', (tester) async {
    await _pump(tester, const Scaffold(body: WelcomeScreen()));

    expect(find.text('Welcome to geome,'), findsOneWidget);

    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(
      find.textContaining('Already have an account?', findRichText: true),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('social buttons explain they are not available', (tester) async {
    await _pump(tester, const Scaffold(body: WelcomeScreen()));

    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    expect(find.text('Google sign-in is not available yet.'), findsOneWidget);
  });

  testWidgets('social button keeps the icon at the left edge', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 340,
            child: SocialAuthButton(
              provider: SocialProvider.google,
              label: 'Continue with Google',
              onPressed: () {},
            ),
          ),
        ),
      ),
    ));

    final button = tester.getRect(find.byType(SocialAuthButton));
    final icon = tester.getRect(find.byType(SvgPicture));
    final label = tester.getRect(find.text('Continue with Google'));

    expect(icon.center.dx - button.left, moreOrLessEquals(42, epsilon: 1));
    expect(icon.center.dy, moreOrLessEquals(button.center.dy, epsilon: 1));
    expect(label.left, greaterThan(icon.right));
  });

  testWidgets('login validates empty fields', (tester) async {
    await _pump(tester, const LoginScreen());

    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pump();

    expect(find.text('Enter your email'), findsWidgets);
    expect(find.text('Enter your password'), findsWidgets);
  });

  testWidgets('register validates fields', (tester) async {
    await _pump(tester, const RegisterScreen());

    await tester.enterText(find.byType(TextFormField).at(0), 'ab');
    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(2), '123');
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('At least 3 characters'), findsOneWidget);
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsWidgets);
  });
}
