import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/widgets/app_button.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/screens/welcome_screen.dart';
import '../data/profile.dart';
import '../data/profile_repository.dart';
import '../widgets/profile_settings_form.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.onOpenCollections});

  final VoidCallback? onOpenCollections;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: AuthRepository.instance.authStateChanges,
      builder: (context, _) {
        if (!AuthRepository.instance.isLoggedIn) return const WelcomeScreen();
        return _UserView(
          key: ValueKey(AuthRepository.instance.currentUser!.id),
          onOpenCollections: onOpenCollections,
        );
      },
    );
  }
}

class _UserView extends StatefulWidget {
  const _UserView({super.key, this.onOpenCollections});

  final VoidCallback? onOpenCollections;

  @override
  State<_UserView> createState() => _UserViewState();
}

class _UserViewState extends State<_UserView> {
  late Future<Profile?> _profileFuture = _loadProfile();

  Future<Profile?> _loadProfile() =>
      ProfileRepository.instance.getCurrentProfile();

  void _reload() {
    setState(() {
      _profileFuture = _loadProfile();
    });
  }

  Future<void> _logOut() async {
    try {
      await AuthRepository.instance.signOut();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthRepository.instance.currentUser?.email ?? '';

    return SafeArea(
      child: FutureBuilder<Profile?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.hasError
                          ? errorMessage(snapshot.error!)
                          : 'Profile not found.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    AppButton(label: 'Try again', onPressed: _reload),
                    const SizedBox(height: 12),
                    AppButton(
                      label: 'Log out',
                      variant: AppButtonVariant.secondary,
                      onPressed: _logOut,
                    ),
                  ],
                ),
              ),
            );
          }

          return ProfileSettingsForm(
            key: ValueKey(snapshot.data!.id),
            profile: snapshot.data!,
            email: email,
            onLogOut: _logOut,
            onOpenCollections: widget.onOpenCollections,
          );
        },
      ),
    );
  }
}
