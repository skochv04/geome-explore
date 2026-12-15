import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../shared/data/photo_storage.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dropdown_field.dart';
import '../../../shared/widgets/app_field_label.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/validators.dart';
import '../../city/data/city.dart';
import '../../city/data/city_selection.dart';
import '../data/profile.dart';
import '../data/profile_repository.dart';
import 'profile_avatar.dart';

class ProfileSettingsForm extends StatefulWidget {
  const ProfileSettingsForm({
    super.key,
    required this.profile,
    required this.email,
    required this.onLogOut,
    this.onOpenCollections,
  });

  final Profile profile;
  final String email;
  final VoidCallback onLogOut;
  final VoidCallback? onOpenCollections;

  @override
  State<ProfileSettingsForm> createState() => _ProfileSettingsFormState();
}

class _ProfileSettingsFormState extends State<ProfileSettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final _usernameController = TextEditingController(
    text: widget.profile.username,
  );
  late final _emailController = TextEditingController(text: widget.email);
  final _passwordController = TextEditingController();

  late String _savedUsername = widget.profile.username;
  late String? _avatarUrl = widget.profile.avatarUrl;
  City? _city;
  bool _saving = false;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onChanged);
    _passwordController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool _hasChanges(CitySelection selection) =>
      _usernameController.text.trim() != _savedUsername ||
      _passwordController.text.isNotEmpty ||
      (_city != null && _city!.id != selection.selectedCity?.id);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changePhoto() async {
    setState(() => _uploadingPhoto = true);
    try {
      final url = await PhotoStorage.instance.pickAndUpload(
        PhotoBuckets.avatars,
        maxSize: 512,
      );
      if (url == null) return;
      await ProfileRepository.instance.updateAvatarUrl(url);
      if (!mounted) return;
      setState(() => _avatarUrl = url);
      _showMessage('Photo updated.');
    } catch (e) {
      if (mounted) _showMessage(errorMessage(e));
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final selection = CitySelectionScope.of(context);

    setState(() => _saving = true);
    try {
      final username = _usernameController.text.trim();
      if (username != _savedUsername) {
        await ProfileRepository.instance.updateUsername(username);
        _savedUsername = username;
      }
      if (_passwordController.text.isNotEmpty) {
        await AuthRepository.instance.updatePassword(_passwordController.text);
        _passwordController.clear();
      }
      final city = _city;
      if (city != null && city.id != selection.selectedCity?.id) {
        await selection.select(city);
      }
      if (mounted) _showMessage('Profile saved.');
    } catch (e) {
      if (mounted) _showMessage(errorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selection = CitySelectionScope.of(context);
    final city = _city ?? selection.selectedCity;
    final memberSince = formatDate(widget.profile.createdAt);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(25, 16, 25, 24),
        children: [
          Text(
            'Profile',
            style: AppTextStyles.heading.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: ProfileAvatar(
              username: _savedUsername,
              imageUrl: _avatarUrl,
              onEditPhoto: _saving || _uploadingPhoto ? null : _changePhoto,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Member since $memberSince',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.gray),
          ),
          const SizedBox(height: 16),
          if (widget.onOpenCollections != null) ...[
            _MyCollectionsTile(onTap: widget.onOpenCollections!),
            const SizedBox(height: 20),
          ],
          AppTextField(
            controller: _usernameController,
            label: 'Name',
            hint: 'Name or nickname',
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
            validator: Validators.username,
          ),
          AppTextField(
            controller: _emailController,
            label: 'Email',
            enabled: false,
          ),
          AppTextField(
            controller: _passwordController,
            label: 'New password',
            hint: 'Leave empty to keep current',
            isPassword: true,
            autofillHints: const [AutofillHints.newPassword],
            validator: (v) =>
                (v == null || v.isEmpty) ? null : Validators.password(v),
          ),
          AppDropdownField<City>(
            label: 'Current city',
            hint: 'Choose a city',
            items: selection.cities,
            value: selection.cities.contains(city) ? city : null,
            itemLabel: (c) => '${c.name}, ${c.country}',
            onChanged: _saving ? null : (c) => setState(() => _city = c),
          ),
          const AppFieldLabel('Theme'),
          ListenableBuilder(
            listenable: ThemeController.instance,
            builder: (context, _) => AppSegmentedControl<ThemeMode>(
              segments: const [
                (ThemeMode.system, 'System'),
                (ThemeMode.light, 'Light'),
                (ThemeMode.dark, 'Dark'),
              ],
              selected: ThemeController.instance.mode,
              onChanged: ThemeController.instance.setMode,
            ),
          ),
          const SizedBox(height: 18),
          const SizedBox(height: 6),
          AppButton(
            label: 'Save',
            size: AppButtonSize.large,
            isLoading: _saving,
            onPressed: _hasChanges(selection) ? _save : null,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Log out',
            icon: Icons.logout,
            variant: AppButtonVariant.secondary,
            onPressed: _saving ? null : widget.onLogOut,
          ),
        ],
      ),
    );
  }
}

class _MyCollectionsTile extends StatelessWidget {
  const _MyCollectionsTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.lightGray),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              const Icon(
                Icons.collections_bookmark_outlined,
                color: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'My collections',
                  style: AppTextStyles.bodySemiBold.copyWith(
                    color: AppColors.dark,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.gray),
            ],
          ),
        ),
      ),
    );
  }
}
