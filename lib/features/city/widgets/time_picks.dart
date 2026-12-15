import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../explore/data/city_catalog.dart';
import '../../explore/data/explore_filter.dart';
import '../../explore/data/explore_repository.dart';
import '../../posts/screens/post_details_screen.dart';
import '../data/city.dart';
import 'section_header.dart';

class TimePicks extends StatefulWidget {
  const TimePicks({
    super.key,
    required this.city,
    required this.onSeeAll,
    this.repository,
  });

  final City city;
  final ValueChanged<int> onSeeAll;
  final ExploreRepository? repository;

  static const options = [
    (60, '1 h'),
    (120, '2 h'),
    (240, 'Half day'),
    (1440, 'Full day'),
  ];

  @override
  State<TimePicks> createState() => _TimePicksState();
}

class _TimePicksState extends State<TimePicks> {
  static const _limit = 3;

  int _minutes = 120;
  final _results = <int, Future<List<CityPost>>>{};

  Future<List<CityPost>> _load(int minutes) =>
      _results[minutes] ??= (widget.repository ?? ExploreRepository.instance)
          .getPosts(widget.city.id, filter: ExploreFilter(maxDuration: minutes))
          .then((page) => page.items.take(_limit).toList());

  @override
  void didUpdateWidget(TimePicks oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.city.id != widget.city.id) _results.clear();
  }

  void _reload() => setState(() => _results.remove(_minutes));

  String get _label =>
      TimePicks.options.firstWhere((option) => option.$1 == _minutes).$2;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'How much time do you have?',
          onSeeAll: () => widget.onSeeAll(_minutes),
        ),
        AppSegmentedControl<int>(
          segments: TimePicks.options,
          selected: _minutes,
          onChanged: (minutes) => setState(() => _minutes = minutes),
        ),
        FutureBuilder<List<CityPost>>(
          future: _load(_minutes),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 96,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Row(
                children: [
                  const Expanded(child: Text('Could not load collections.')),
                  TextButton(
                    onPressed: _reload,
                    child: const Text('Try again'),
                  ),
                ],
              );
            }
            final posts = snapshot.data!;
            if (posts.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Nothing fits into $_label yet. Try more time.',
                  style: AppTextStyles.body.copyWith(color: AppColors.gray),
                ),
              );
            }
            return Column(
              children: [
                for (final post in posts)
                  _CompactPostTile(
                    post: post,
                    fallbackImageUrl: widget.city.imageUrl,
                    onClosed: _reload,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CompactPostTile extends StatelessWidget {
  const _CompactPostTile({
    required this.post,
    required this.onClosed,
    this.fallbackImageUrl,
  });

  final CityPost post;
  final String? fallbackImageUrl;
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) {
    final author = post.authorName?.trim() ?? '';
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PostDetailsScreen(postId: post.id),
          ),
        );
        onClosed();
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 76,
                height: 60,
                child: NetworkPhoto(
                  urls: [post.coverUrl, post.cityImageUrl, fallbackImageUrl],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySemiBold.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatDuration(post.durationMinutes),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (author.isNotEmpty)
                        Expanded(
                          child: Text(
                            '  ·  $author',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.gray,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.lightGray),
          ],
        ),
      ),
    );
  }
}
