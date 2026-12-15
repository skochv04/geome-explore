import 'package:flutter/material.dart';

import '../data/city_catalog.dart';
import 'post_card.dart';

class PostCarousel extends StatelessWidget {
  const PostCarousel({
    super.key,
    required this.posts,
    this.fallbackImageUrl,
    this.edgePadding = 24,
    this.cardWidth = 165,
    this.onPostClosed,
  });

  final List<CityPost> posts;
  final String? fallbackImageUrl;
  final double edgePadding;
  final double cardWidth;
  final VoidCallback? onPostClosed;

  @override
  Widget build(BuildContext context) {
    final height = PostCard.heightFor(context, cardWidth);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth + 2 * edgePadding;
        return SizedBox(
          height: height,
          child: OverflowBox(
            minWidth: width,
            maxWidth: width,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: edgePadding),
              itemCount: posts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: PostCard(
                  post: posts[index],
                  fallbackImageUrl: fallbackImageUrl,
                  onClosed: onPostClosed,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
