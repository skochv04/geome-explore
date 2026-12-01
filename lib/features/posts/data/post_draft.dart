import '../../explore/data/city_catalog.dart';
import 'post_details.dart';

class DraftStep {
  DraftStep({
    required this.place,
    this.id,
    this.description = '',
    List<String>? photoUrls,
  }) : photoUrls = photoUrls ?? [];

  final int? id;
  final CityPlace place;
  String description;
  final List<String> photoUrls;

  bool get isNewPlace => place.id == null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'place_id': place.id,
    if (place.id == null)
      'new_place': {'name': place.name, 'address': place.address},
    'description': description,
  };
}

class PostDraft {
  PostDraft({
    this.cityId,
    this.postId,
    this.title = '',
    this.description = '',
    this.durationMinutes,
    this.coverUrl,
    Set<int>? categoryIds,
    List<DraftStep>? steps,
  }) : categoryIds = categoryIds ?? {},
       steps = steps ?? [];

  factory PostDraft.fromDetails(PostDetails details) {
    final post = details.post;
    return PostDraft(
      postId: post.id,
      cityId: details.city?.id,
      title: post.title,
      description: post.description ?? '',
      durationMinutes: post.durationMinutes,
      coverUrl: post.coverUrl,
      categoryIds: {for (final category in details.categories) category.id},
      steps: [
        for (final entry in details.places)
          DraftStep(
            id: entry.id,
            place: CityPlace(
              id: entry.placeId,
              name: entry.place?.name ?? 'Place unavailable',
              address: entry.place?.address,
            ),
            description: entry.description ?? '',
            photoUrls: [...entry.photoUrls],
          ),
      ],
    );
  }

  final int? postId;
  int? cityId;
  String title;
  String description;
  int? durationMinutes;
  String? coverUrl;
  final Set<int> categoryIds;
  final List<DraftStep> steps;

  bool get isNew => postId == null;
}
