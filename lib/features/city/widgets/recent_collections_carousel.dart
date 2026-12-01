import 'package:flutter/material.dart';

import '../../explore/data/city_catalog.dart';
import '../../explore/data/explore_filter.dart';
import '../../explore/data/explore_repository.dart';
import '../../explore/widgets/post_card.dart';
import '../data/city.dart';

class RecentCollectionsCarousel extends StatefulWidget {
  const RecentCollectionsCarousel({
    super.key,
    required this.city,
    required this.onSeeAll,
    this.edgePadding = 24,
    this.title = 'Recently added',
    this.sort = PostSort.newest,
    this.emptyText = 'No collections in this city yet.',
  });

  final City city;
  final VoidCallback onSeeAll;
  final double edgePadding;
  final String title;
  final PostSort sort;
  final String emptyText;

  @override
  State<RecentCollectionsCarousel> createState() =>
      _RecentCollectionsCarouselState();
}

class _RecentCollectionsCarouselState extends State<RecentCollectionsCarousel> {
  static const int _limit = 10;
  static const double _cardWidth = 165;

  late Future<List<CityPost>> _future = _load();

  Future<List<CityPost>> _load() async {
    final page = await ExploreRepository.instance.getPosts(
      widget.city.id,
      filter: ExploreFilter(sort: widget.sort),
    );
    return page.items
        .where(
          (post) =>
              widget.sort != PostSort.mostSaved ||
              (post.visibleSaveCount ?? 0) > 0,
        )
        .take(_limit)
        .toList();
  }

  @override
  void didUpdateWidget(RecentCollectionsCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.city.id != widget.city.id || oldWidget.sort != widget.sort) {
      _future = _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = PostCard.heightFor(context, _cardWidth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              TextButton(
                onPressed: widget.onSeeAll,
                child: const Text('See all'),
              ),
            ],
          ),
        ),
        FutureBuilder<List<CityPost>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return SizedBox(
                height: height,
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Row(
                children: [
                  const Expanded(child: Text('Could not load collections.')),
                  TextButton(
                    onPressed: () => setState(() => _future = _load()),
                    child: const Text('Try again'),
                  ),
                ],
              );
            }
            final posts = snapshot.data!;
            if (posts.isEmpty) {
              return Text(widget.emptyText);
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth + 2 * widget.edgePadding;
                return SizedBox(
                  height: height,
                  child: OverflowBox(
                    minWidth: width,
                    maxWidth: width,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.edgePadding,
                      ),
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) => SizedBox(
                        width: _cardWidth,
                        child: PostCard(
                          post: posts[index],
                          fallbackImageUrl: widget.city.imageUrl,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
