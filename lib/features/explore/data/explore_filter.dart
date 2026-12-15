enum PostSort { newest, mostSaved, shortest }

class ExploreFilter {
  const ExploreFilter({
    this.query = '',
    this.maxDuration,
    this.categoryId,
    this.sort = PostSort.newest,
  });

  final String query;
  final int? maxDuration;
  final int? categoryId;
  final PostSort sort;

  static const durationOptions = {
    0: 'Any',
    120: 'Up to 2 h',
    300: 'Up to 5 h',
    1440: 'Full day',
  };
}
