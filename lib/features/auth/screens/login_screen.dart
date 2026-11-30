import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/faded_divider.dart';
import '../data/auth_repository.dart';
import '../validators.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_switch_link.dart';
import '../widgets/social_auth_button.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await AuthRepository.instance.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToRegister() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AuthFormLayout(
        title: 'Log in',
        subtitle: 'Enter your details to log in to your profile',
        children: [
          AppTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'Enter your email',
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            validator: Validators.email,
          ),
          AppTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Enter your password',
            isPassword: true,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _logIn(),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Enter your password' : null,
            bottomSpacing: 4,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => showAuthComingSoon(context, 'Password reset'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text.rich(
                TextSpan(
                  style: AppTextStyles.caption.copyWith(color: AppColors.gray),
                  children: [
                    const TextSpan(text: 'Forgot password? '),
                    TextSpan(
                      text: 'Reset',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppButton(
            label: 'Log in',
            isLoading: _isLoading,
            onPressed: _logIn,
          ),
          const SizedBox(height: 16),
          const FadedDivider(),
          const SizedBox(height: 11),
          Text(
            'or',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.dark),
          ),
          const SizedBox(height: 13),
          SocialAuthButton(
            provider: SocialProvider.google,
            label: 'Log in with Google',
            onPressed: () => showAuthComingSoon(context, 'Google sign-in'),
          ),
          const SizedBox(height: 12),
          SocialAuthButton(
            provider: SocialProvider.facebook,
            label: 'Log in with Facebook',
            onPressed: () => showAuthComingSoon(context, 'Facebook sign-in'),
          ),
          const SizedBox(height: 23),
          const FadedDivider(),
          const SizedBox(height: 8),
          AuthSwitchLink(
            question: "Don't have an account?",
            action: 'Sign up',
            onPressed: _isLoading ? null : _goToRegister,
          ),
        ],
      ),
    );
  }
}
