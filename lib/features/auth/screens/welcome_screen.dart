import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/faded_divider.dart';
import '../widgets/auth_switch_link.dart';
import '../widgets/social_auth_button.dart';
import '../widgets/welcome_hero.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const WelcomeHero(),
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 20, 25, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Welcome to geome,',
                  textAlign: TextAlign.center,
                  style:
                      AppTextStyles.headingXL.copyWith(color: AppColors.dark),
                ),
                const SizedBox(height: 6),
                Text(
                  "it's time to discover the city through others' eyes!",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(color: AppColors.dark),
                ),
                const SizedBox(height: 32),
                AppButton(
                  label: 'Sign up',
                  onPressed: () => _open(context, const RegisterScreen()),
                ),
                const SizedBox(height: 14),
                SocialAuthButton(
                  provider: SocialProvider.google,
                  label: 'Continue with Google',
                  onPressed: () =>
                      showAuthComingSoon(context, 'Google sign-in'),
                ),
                const SizedBox(height: 14),
                SocialAuthButton(
                  provider: SocialProvider.facebook,
                  label: 'Continue with Facebook',
                  onPressed: () =>
                      showAuthComingSoon(context, 'Facebook sign-in'),
                ),
                const SizedBox(height: 23),
                const FadedDivider(),
                const SizedBox(height: 8),
                AuthSwitchLink(
                  question: 'Already have an account?',
                  action: 'Log in',
                  onPressed: () => _open(context, const LoginScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
