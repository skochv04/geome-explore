import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/screens/login_screen.dart';
import 'collections_screen.dart';

class CollectionsTabView extends StatelessWidget {
  const CollectionsTabView({
    super.key,
    required this.initialTab,
    required this.onTabChanged,
    required this.onCreate,
    required this.onExplore,
  });

  final CollectionsTab initialTab;
  final ValueChanged<CollectionsTab> onTabChanged;
  final VoidCallback onCreate;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: AuthRepository.instance.authStateChanges,
      builder: (context, _) {
        if (!AuthRepository.instance.isLoggedIn) {
          return SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.collections_bookmark_outlined,
                      size: 48,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Log in to create collections and see the ones you saved.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(color: AppColors.gray),
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      label: 'Log in',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const LoginScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return CollectionsScreen(
          key: ValueKey(AuthRepository.instance.currentUser?.id),
          initialTab: initialTab,
          onTabChanged: onTabChanged,
          onCreate: onCreate,
          onExplore: onExplore,
        );
      },
    );
  }
}
