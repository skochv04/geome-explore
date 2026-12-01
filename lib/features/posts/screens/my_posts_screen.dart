import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../explore/data/city_catalog.dart';
import '../../explore/widgets/post_grid.dart';
import '../data/post_editor_repository.dart';
import 'post_editor_screen.dart';

class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key, this.cityId, this.repository});

  final int? cityId;
  final PostEditorRepository? repository;

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen> {
  late Future<List<CityPost>> _future = _load();

  Future<List<CityPost>> _load() =>
      (widget.repository ?? PostEditorRepository.instance).getMyPosts();

  void _reload() => setState(() => _future = _load());

  Future<void> _create() async {
    await PostEditorScreen.create(context, cityId: widget.cityId);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(25, 8, 25, 32),
          children: [
            Row(
              children: [
                Transform.translate(
                  offset: const Offset(-12, 0),
                  child: const BackButton(color: AppColors.dark),
                ),
                Expanded(
                  child: Text(
                    'My collections',
                    style: AppTextStyles.heading.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.dark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'New collection',
              icon: Icons.add,
              onPressed: _create,
            ),
            const SizedBox(height: 24),
            FutureBuilder<List<CityPost>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Column(
                    children: [
                      const Text('Could not load your collections.'),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Try again',
                        variant: AppButtonVariant.secondary,
                        onPressed: _reload,
                      ),
                    ],
                  );
                }
                final posts = snapshot.data!;
                if (posts.isEmpty) {
                  return Text(
                    "You haven't created any collections yet.",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(color: AppColors.gray),
                  );
                }
                return PostGrid(posts: posts, onPostClosed: _reload);
              },
            ),
          ],
        ),
      ),
    );
  }
}
