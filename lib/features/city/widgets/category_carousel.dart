import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../explore/data/city_catalog.dart';
import '../../explore/widgets/category_icon.dart';

class CategoryCarousel extends StatelessWidget {
  const CategoryCarousel({
    super.key,
    required this.categories,
    required this.onSelected,
    this.edgePadding = 24,
  });

  final List<PostCategory> categories;
  final ValueChanged<PostCategory> onSelected;
  final double edgePadding;

  static const double cardWidth = 107;
  static const double cardHeight = 71;
  static const double _shadowSpace = 6;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth + 2 * edgePadding;
        return SizedBox(
          height: cardHeight + 2 * _shadowSpace,
          child: OverflowBox(
            minWidth: width,
            maxWidth: width,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: edgePadding,
                vertical: _shadowSpace,
              ),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = categories[index];
                return CategoryCard(
                  category: category,
                  onTap: () => onSelected(category),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});

  final PostCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(15);
    return Semantics(
      button: true,
      label: category.name,
      excludeSemantics: true,
      child: SizedBox(
        width: CategoryCarousel.cardWidth,
        height: CategoryCarousel.cardHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(
                color: Color(0x40878787),
                blurRadius: 4,
                offset: Offset(1, 1),
              ),
            ],
          ),
          child: Material(
            color: AppColors.surface,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 9, 4, 6),
                child: Column(
                  children: [
                    Icon(
                      categoryIcon(category.name),
                      size: 26,
                      color: AppColors.primary,
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          category.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.cardText.copyWith(
                            color: AppColors.dark,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
