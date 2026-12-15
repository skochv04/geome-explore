import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dropdown_field.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../explore/data/city_catalog.dart';
import '../../explore/data/explore_filter.dart';
import '../../explore/widgets/post_grid.dart';
import '../../profile/data/profile.dart';
import '../data/user_profile_repository.dart';

typedef _UserData = ({
  Profile? profile,
  List<CityPost> collections,
  List<PostCategory> categories,
});

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key, required this.userId, this.repository});

  final String userId;
  final UserProfileRepository? repository;

  static Future<void> open(BuildContext context, String userId) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => UserProfileScreen(userId: userId),
        ),
      );

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late Future<_UserData> _future = _load();
  final _search = TextEditingController();
  ExploreFilter _filter = const ExploreFilter();
  int? _cityId;

  UserProfileRepository get _repository =>
      widget.repository ?? UserProfileRepository.instance;

  Future<_UserData> _load() async {
    final results = await Future.wait<Object?>([
      _repository.getProfile(widget.userId),
      _repository.getCollections(widget.userId),
      _repository.getCategories(),
    ]);
    return (
      profile: results[0] as Profile?,
      collections: results[1] as List<CityPost>,
      categories: results[2] as List<PostCategory>,
    );
  }

  void _reload() => setState(() => _future = _load());

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _update(ExploreFilter filter) => setState(() => _filter = filter);

  ExploreFilter _copy({
    String? query,
    int? Function()? maxDuration,
    int? Function()? categoryId,
    PostSort? sort,
  }) => ExploreFilter(
    query: query ?? _filter.query,
    maxDuration: maxDuration == null ? _filter.maxDuration : maxDuration(),
    categoryId: categoryId == null ? _filter.categoryId : categoryId(),
    sort: sort ?? _filter.sort,
  );

  List<CityPost> _visible(List<CityPost> posts) {
    final query = _filter.query.trim().toLowerCase();
    final result = [
      for (final post in posts)
        if ((_cityId == null || post.cityId == _cityId) &&
            (_filter.maxDuration == null ||
                post.durationMinutes <= _filter.maxDuration!) &&
            (_filter.categoryId == null ||
                post.categoryIds.contains(_filter.categoryId)) &&
            (query.isEmpty ||
                '${post.title} ${post.description ?? ''} ${post.cityName ?? ''}'
                    .toLowerCase()
                    .contains(query)))
          post,
    ];
    switch (_filter.sort) {
      case PostSort.newest:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case PostSort.mostSaved:
        result.sort(
          (a, b) =>
              (b.visibleSaveCount ?? 0).compareTo(a.visibleSaveCount ?? 0),
        );
      case PostSort.shortest:
        result.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_UserData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return AppBackButton.above(
                const Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return AppBackButton.above(
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Could not load this profile. Please try again.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        AppButton(label: 'Try again', onPressed: _reload),
                      ],
                    ),
                  ),
                ),
              );
            }
            final data = snapshot.data!;
            final profile = data.profile;
            if (profile == null) {
              return AppBackButton.above(
                const Center(child: Text('Profile not found.')),
              );
            }
            return _content(profile, data.collections, data.categories);
          },
        ),
      ),
    );
  }

  Widget _content(
    Profile profile,
    List<CityPost> collections,
    List<PostCategory> categories,
  ) {
    final totalSaves = collections.fold<int>(
      0,
      (sum, post) => sum + (post.visibleSaveCount ?? 0),
    );
    final cities = <int, String>{
      for (final post in collections)
        if (post.cityId != null && post.cityName != null)
          post.cityId!: post.cityName!,
    };
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };
    final visible = _visible(collections);

    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 8, 25, 24),
      children: [
        const AppBackButton(),
        Center(
          child: UserAvatar(
            username: profile.username,
            imageUrl: profile.avatarUrl,
            size: 96,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          profile.username,
          textAlign: TextAlign.center,
          style: AppTextStyles.headingXL.copyWith(color: AppColors.dark),
        ),
        const SizedBox(height: 4),
        Text(
          'Member since ${formatDate(profile.createdAt)}',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(color: AppColors.gray),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Stat(
                value: formatCount(collections.length),
                label: collections.length == 1 ? 'collection' : 'collections',
              ),
            ),
            Expanded(
              child: _Stat(
                value: formatCount(cities.length),
                label: cities.length == 1 ? 'city' : 'cities',
              ),
            ),
            Expanded(
              child: _Stat(
                value: formatCount(totalSaves),
                label: totalSaves == 1 ? 'save' : 'saves',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Collections', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        if (collections.isEmpty)
          Text(
            "${profile.username} hasn't created any collections yet.",
            style: AppTextStyles.body.copyWith(color: AppColors.gray),
          )
        else ...[
          AppTextField(
            controller: _search,
            hint: 'Search collections',
            textInputAction: TextInputAction.search,
            onSubmitted: (value) => _update(_copy(query: value.trim())),
            suffixIcon: IconButton(
              tooltip: 'Search',
              iconSize: 20,
              color: AppColors.primary,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.search),
              onPressed: () => _update(_copy(query: _search.text.trim())),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppDropdownField<int>(
                  label: 'Duration',
                  value: _filter.maxDuration ?? 0,
                  items: ExploreFilter.durationOptions.keys.toList(),
                  itemLabel: (minutes) =>
                      ExploreFilter.durationOptions[minutes]!,
                  onChanged: (value) => _update(
                    _copy(maxDuration: () => value == 0 ? null : value),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppDropdownField<PostSort>(
                  label: 'Sort by',
                  value: _filter.sort,
                  items: PostSort.values,
                  itemLabel: (sort) => switch (sort) {
                    PostSort.newest => 'Newest',
                    PostSort.mostSaved => 'Most saved',
                    PostSort.shortest => 'Shortest',
                  },
                  onChanged: (value) {
                    if (value != null) _update(_copy(sort: value));
                  },
                ),
              ),
            ],
          ),
          AppDropdownField<int>(
            label: 'Category',
            value: _filter.categoryId ?? 0,
            items: [0, ...categoryNames.keys],
            itemLabel: (id) =>
                id == 0 ? 'All categories' : categoryNames[id] ?? 'Category',
            onChanged: (value) =>
                _update(_copy(categoryId: () => value == 0 ? null : value)),
          ),
          if (cities.length > 1) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All cities'),
                  selected: _cityId == null,
                  onSelected: (_) => setState(() => _cityId = null),
                ),
                for (final MapEntry(key: id, value: name) in cities.entries)
                  ChoiceChip(
                    label: Text(name),
                    selected: _cityId == id,
                    onSelected: (_) => setState(() => _cityId = id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (visible.isEmpty)
            Text(
              'No collections match these filters.',
              style: AppTextStyles.body.copyWith(color: AppColors.gray),
            )
          else
            PostGrid(posts: visible, onPostClosed: _reload),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.heading.copyWith(color: AppColors.dark),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.gray),
        ),
      ],
    );
  }
}
