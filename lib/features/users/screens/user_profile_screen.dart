import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_back_button.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/network_photo.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../explore/data/city_catalog.dart';
import '../../explore/widgets/post_grid.dart';
import '../../posts/screens/post_details_screen.dart';
import '../../profile/data/profile.dart';
import '../data/user_comment.dart';
import '../data/user_profile_repository.dart';

enum _Tab { collections, comments }

typedef _UserData = ({
  Profile? profile,
  List<CityPost> collections,
  List<UserComment> comments,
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
  _Tab _tab = _Tab.collections;
  int? _cityId;

  UserProfileRepository get _repository =>
      widget.repository ?? UserProfileRepository.instance;

  Future<_UserData> _load() async {
    final results = await Future.wait<Object?>([
      _repository.getProfile(widget.userId),
      _repository.getCollections(widget.userId),
      _repository.getComments(widget.userId),
    ]);
    return (
      profile: results[0] as Profile?,
      collections: results[1] as List<CityPost>,
      comments: results[2] as List<UserComment>,
    );
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _openComment(UserComment comment) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          PostDetailsScreen(postId: comment.postId, focusCommentId: comment.id),
    ),
  );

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
            return _content(profile, data.collections, data.comments);
          },
        ),
      ),
    );
  }

  Widget _content(
    Profile profile,
    List<CityPost> collections,
    List<UserComment> comments,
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
    final cityId = cities.containsKey(_cityId) ? _cityId : null;
    final visible = [
      for (final post in collections)
        if (cityId == null || post.cityId == cityId) post,
    ];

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
        AppSegmentedControl<_Tab>(
          segments: const [
            (_Tab.collections, 'Collections'),
            (_Tab.comments, 'Comments'),
          ],
          selected: _tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: 16),
        if (_tab == _Tab.collections) ...[
          if (collections.isEmpty)
            _Empty("${profile.username} hasn't created any collections yet.")
          else ...[
            if (cities.length > 1) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All cities'),
                    selected: cityId == null,
                    onSelected: (_) => setState(() => _cityId = null),
                  ),
                  for (final MapEntry(key: id, value: name) in cities.entries)
                    ChoiceChip(
                      label: Text(name),
                      selected: cityId == id,
                      onSelected: (_) => setState(() => _cityId = id),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            PostGrid(posts: visible, onPostClosed: _reload),
          ],
        ] else if (comments.isEmpty)
          _Empty("${profile.username} hasn't commented on anything yet.")
        else
          for (final (index, comment) in comments.indexed) ...[
            if (index > 0) Divider(height: 1, color: AppColors.lightGray),
            _CommentTile(
              comment: comment,
              profile: profile,
              onTap: () => _openComment(comment),
            ),
          ],
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: AppTextStyles.body.copyWith(color: AppColors.gray),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.profile,
    required this.onTap,
  });

  static const double _cover = 56;

  final UserComment comment;
  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = comment.postTitle?.trim() ?? '';
    final caption = AppTextStyles.caption.copyWith(color: AppColors.gray);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: _cover + 4,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox.square(
                      dimension: _cover,
                      child: NetworkPhoto(
                        urls: [comment.coverUrl, comment.cityImageUrl],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: UserAvatar(
                      username: profile.username,
                      imageUrl: profile.avatarUrl,
                      size: 24,
                      borderColor: AppColors.background,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: profile.username,
                          style: AppTextStyles.bodySemiBold.copyWith(
                            color: AppColors.dark,
                          ),
                        ),
                        TextSpan(
                          text: '  ${formatRelativeDate(comment.createdAt)}',
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: caption,
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: comment.isReply ? 'Reply on ' : 'On '),
                        TextSpan(
                          text: title.isEmpty ? 'a collection' : title,
                          style: caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: caption,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    comment.content,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(color: AppColors.dark),
                  ),
                  if (comment.likeCount > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.favorite,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(formatCount(comment.likeCount), style: caption),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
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
