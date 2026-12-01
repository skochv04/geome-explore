import 'package:flutter/material.dart';

import '../data/city_catalog.dart';
import 'post_card.dart';

class PostGrid extends StatelessWidget {
  const PostGrid({
    super.key,
    required this.posts,
    this.fallbackImageUrl,
    this.onPostClosed,
  });

  final List<CityPost> posts;
  final String? fallbackImageUrl;
  final VoidCallback? onPostClosed;

  static const double _spacing = 12;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _spacing) / 2;
        return Wrap(
          spacing: _spacing,
          runSpacing: 16,
          children: [
            for (final post in posts)
              SizedBox(
                width: width,
                child: PostCard(
                  post: post,
                  fallbackImageUrl: fallbackImageUrl,
                  onClosed: onPostClosed,
                ),
              ),
          ],
        );
      },
    );
  }
}
