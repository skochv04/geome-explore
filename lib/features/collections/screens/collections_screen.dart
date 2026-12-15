import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../explore/data/city_catalog.dart';
import '../../explore/widgets/post_grid.dart';
import '../../saved/data/saved_posts_controller.dart';
import '../data/collections_repository.dart';

enum CollectionsTab { mine, saved }

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({
    super.key,
    this.initialTab = CollectionsTab.mine,
    this.onTabChanged,
    this.onCreate,
    this.onExplore,
    this.repository,
  });

  final CollectionsTab initialTab;
  final ValueChanged<CollectionsTab>? onTabChanged;
  final VoidCallback? onCreate;
  final VoidCallback? onExplore;
  final CollectionsRepository? repository;

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  late CollectionsTab _tab = widget.initialTab;
  late Future<List<CityPost>> _mine;
  late Future<List<CityPost>> _saved;
  int? _cityId;

  CollectionsRepository get _repository =>
      widget.repository ?? CollectionsRepository.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _mine = _repository.getMyPosts();
    _saved = _repository.getSavedPosts();
  }

  void _reload() => setState(_load);

  void _selectTab(CollectionsTab tab) {
    setState(() {
      _tab = tab;
      _cityId = null;
    });
    widget.onTabChanged?.call(tab);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(25, 16, 25, 24),
        children: [
          Text(
            'Library',
            style: AppTextStyles.heading.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 14),
          AppSegmentedControl<CollectionsTab>(
            segments: [
              (CollectionsTab.mine, 'My collections'),
              (CollectionsTab.saved, 'Saved'),
            ],
            selected: _tab,
            onChanged: _selectTab,
          ),
          const SizedBox(height: 18),
          FutureBuilder<List<CityPost>>(
            key: ValueKey(_tab),
            future: _tab == CollectionsTab.mine ? _mine : _saved,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return _Message(
                  text: 'Could not load collections.',
                  action: AppButton(
                    label: 'Try again',
                    variant: AppButtonVariant.secondary,
                    onPressed: _reload,
                  ),
                );
              }
              if (_tab == CollectionsTab.mine) return _content(snapshot.data!);
              final saved = SavedPostsController.instance;
              return ListenableBuilder(
                listenable: saved,
                builder: (context, _) => _content([
                  for (final post in snapshot.data!)
                    if (!saved.isLoaded || saved.isSaved(post.id)) post,
                ]),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _content(List<CityPost> posts) {
    if (posts.isEmpty) {
      return _tab == CollectionsTab.mine
          ? _Message(
              text: "You haven't created any collections yet.",
              action: widget.onCreate == null
                  ? null
                  : AppButton(
                      label: 'Create collection',
                      icon: Icons.add,
                      onPressed: widget.onCreate,
                    ),
            )
          : _Message(
              text: 'Save collections you like to find them here.',
              action: widget.onExplore == null
                  ? null
                  : AppButton(
                      label: 'Explore collections',
                      variant: AppButtonVariant.secondary,
                      onPressed: widget.onExplore,
                    ),
            );
    }

    final cities = <int, String>{
      for (final post in posts)
        if (post.cityId != null && post.cityName != null)
          post.cityId!: post.cityName!,
    };
    final visible = _cityId == null
        ? posts
        : posts.where((post) => post.cityId == _cityId).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cities.length > 1) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CityChip(
                label: 'All',
                selected: _cityId == null,
                onTap: () => setState(() => _cityId = null),
              ),
              for (final MapEntry(key: id, value: name) in cities.entries)
                _CityChip(
                  label: name,
                  selected: _cityId == id,
                  onTap: () => setState(() => _cityId = id),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        PostGrid(posts: visible, onPostClosed: _reload),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.gray),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

class _CityChip extends StatelessWidget {
  const _CityChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.lightBlue : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.lightGray,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.small.copyWith(
              color: selected ? AppColors.primary : AppColors.dark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
