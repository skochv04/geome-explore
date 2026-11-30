import 'package:flutter/material.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/auth_repository.dart';
import '../validators.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_switch_link.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final loggedIn = await AuthRepository.instance.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        username: _usernameController.text,
      );
      if (!mounted) return;

      if (loggedIn) {
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Check your email to confirm the account, then log in.'),
        ));
        _goToLogin();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AuthFormLayout(
        title: 'Sign up',
        subtitle: 'Fill in all fields to create an account',
        children: [
          AppTextField(
            controller: _usernameController,
            label: "What's your name?",
            hint: 'Name or nickname',
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
            validator: Validators.username,
          ),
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
            hint: 'At least 6 characters',
            isPassword: true,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _signUp(),
            validator: Validators.password,
          ),
          const SizedBox(height: 14),
          AppButton(
            label: 'Create account',
            size: AppButtonSize.large,
            isLoading: _isLoading,
            onPressed: _signUp,
          ),
          const SizedBox(height: 6),
          AuthSwitchLink(
            question: 'Already have an account?',
            action: 'Log in',
            onPressed: _isLoading ? null : _goToLogin,
          ),
        ],
      ),
    );
  }
}
