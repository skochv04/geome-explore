import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_dropdown_field.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../city/data/city.dart';
import '../../places/screens/place_details_screen.dart';

import '../data/explore_filter.dart';
import '../widgets/city_catalog_view.dart';
import '../widgets/post_grid.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.city,
    required this.initialFilter,
    required this.onFilterChanged,
  });

  final City city;
  final ExploreFilter initialFilter;
  final ValueChanged<ExploreFilter> onFilterChanged;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _durations = {
    0: 'Any',
    120: 'Up to 2 h',
    300: 'Up to 5 h',
    1440: 'Full day',
  };

  late final _search = TextEditingController(text: widget.initialFilter.query);
  late ExploreFilter _filter = widget.initialFilter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _update(ExploreFilter filter) {
    setState(() => _filter = filter);
    widget.onFilterChanged(filter);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CityCatalogView(
        cityId: widget.city.id,
        filter: _filter,
        builder: (context, catalog, pagination) {
          final posts = catalog.posts;
          final query = _filter.query.trim();
          final places = catalog.places;
          final categoryNames = {
            for (final category in catalog.categories)
              category.id: category.name,
          };
          return ListView(
            padding: const EdgeInsets.fromLTRB(25, 16, 25, 24),
            children: [
              Text(
                'Explore ${widget.city.name}',
                style: AppTextStyles.heading.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _search,
                hint: 'Search posts and places',
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _applySearch(),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  iconSize: 20,
                  color: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.search),
                  onPressed: _applySearch,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppDropdownField<int>(
                      label: 'Duration',
                      value: _filter.maxDuration ?? 0,
                      items: _durations.keys.toList(),
                      itemLabel: (minutes) => _durations[minutes]!,
                      onChanged: (value) => _update(
                        ExploreFilter(
                          query: _filter.query,
                          maxDuration: value == 0 ? null : value,
                          categoryId: _filter.categoryId,
                          sort: _filter.sort,
                        ),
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
                        if (value == null) return;
                        _update(
                          ExploreFilter(
                            query: _filter.query,
                            maxDuration: _filter.maxDuration,
                            categoryId: _filter.categoryId,
                            sort: value,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              AppDropdownField<int>(
                label: 'Category',
                value: _filter.categoryId ?? 0,
                items: [
                  0,
                  if (_filter.categoryId != null &&
                      !categoryNames.containsKey(_filter.categoryId))
                    _filter.categoryId!,
                  ...categoryNames.keys,
                ],
                itemLabel: (id) => id == 0
                    ? 'All categories'
                    : categoryNames[id] ?? 'Selected category',
                onChanged: (value) => _update(
                  ExploreFilter(
                    query: _filter.query,
                    maxDuration: _filter.maxDuration,
                    categoryId: value == 0 ? null : value,
                    sort: _filter.sort,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Collections',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              if (posts.isEmpty)
                const Text('No collections match these filters.')
              else
                PostGrid(posts: posts, fallbackImageUrl: widget.city.imageUrl),
              if (query.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Places',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  'Place results match your search; duration and category apply to collections.',
                  style: AppTextStyles.caption.copyWith(color: AppColors.gray),
                ),
                if (places.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No places match your search.'),
                  )
                else
                  for (final place in places)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.place_outlined,
                        color: AppColors.primary,
                      ),
                      titleTextStyle: AppTextStyles.bodySemiBold.copyWith(
                        color: AppColors.dark,
                      ),
                      subtitleTextStyle: AppTextStyles.caption.copyWith(
                        color: AppColors.gray,
                      ),
                      title: Text(place.name),
                      subtitle: place.address == null
                          ? null
                          : Text(place.address!),
                      trailing: place.id == null
                          ? null
                          : const Icon(
                              Icons.chevron_right,
                              color: AppColors.gray,
                            ),
                      onTap: place.id == null
                          ? null
                          : () => PlaceDetailsScreen.open(context, place.id!),
                    ),
              ],
              pagination,
            ],
          );
        },
      ),
    );
  }

  void _applySearch() => _update(
    ExploreFilter(
      query: _search.text.trim(),
      maxDuration: _filter.maxDuration,
      categoryId: _filter.categoryId,
      sort: _filter.sort,
    ),
  );
}
