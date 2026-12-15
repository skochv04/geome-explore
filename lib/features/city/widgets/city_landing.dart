import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../explore/data/explore_filter.dart';
import '../../explore/widgets/city_catalog_view.dart';
import '../data/city.dart';
import 'category_carousel.dart';
import 'city_hero.dart';
import 'recent_collections_carousel.dart';
import 'section_header.dart';
import 'time_picks.dart';

class CityLanding extends StatefulWidget {
  const CityLanding({
    super.key,
    required this.city,
    required this.onChangeCity,
    required this.onExplore,
  });

  final City city;
  final VoidCallback onChangeCity;
  final ValueChanged<ExploreFilter> onExplore;

  @override
  State<CityLanding> createState() => _CityLandingState();
}

class _CityLandingState extends State<CityLanding> {
  static const double _gap = 28;

  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _pastPhoto = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    final past = _scroll.offset > CityHero.photoHeight;
    if (past != _pastPhoto) setState(() => _pastPhoto = past);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _searchNow() =>
      widget.onExplore(ExploreFilter(query: _search.text.trim()));

  @override
  Widget build(BuildContext context) {
    final city = widget.city;
    final description = city.description?.trim() ?? '';
    final topInset = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        ListView(
          controller: _scroll,
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            CityHero(
              city: city,
              onChangeCity: widget.onChangeCity,
              search: AppTextField(
                controller: _search,
                hint: 'Search posts and places',
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchNow(),
                bottomSpacing: 0,
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  iconSize: 20,
                  color: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.search),
                  onPressed: _searchNow,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      description,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.dark,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: _gap),
                  CityCatalogView(
                    cityId: city.id,
                    loadPosts: false,
                    builder: (context, catalog, pagination) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SectionHeader(
                            title: 'Categories',
                            bottomSpacing: 6,
                          ),
                          if (catalog.categories.isEmpty)
                            const Text('No categories available yet.')
                          else
                            CategoryCarousel(
                              categories: catalog.categories,
                              onSelected: (category) => widget.onExplore(
                                ExploreFilter(categoryId: category.id),
                              ),
                            ),
                          pagination,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: _gap - 6),
                  RecentCollectionsCarousel(
                    city: city,
                    onSeeAll: () => widget.onExplore(const ExploreFilter()),
                  ),
                  const SizedBox(height: _gap),
                  TimePicks(
                    city: city,
                    onSeeAll: (minutes) =>
                        widget.onExplore(ExploreFilter(maxDuration: minutes)),
                  ),
                  const SizedBox(height: _gap),
                  RecentCollectionsCarousel(
                    city: city,
                    title: 'Popular collections',
                    sort: PostSort.mostSaved,
                    emptyText: 'No saved collections in this city yet.',
                    onSeeAll: () => widget.onExplore(
                      const ExploreFilter(sort: PostSort.mostSaved),
                    ),
                  ),
                  const SizedBox(height: _gap),
                  AppButton(
                    label: 'See all collections',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => widget.onExplore(const ExploreFilter()),
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topInset,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _pastPhoto ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: const ColoredBox(color: AppColors.background),
            ),
          ),
        ),
      ],
    );
  }
}
