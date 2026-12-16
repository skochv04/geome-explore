class UserComment {
  const UserComment({
    required this.id,
    required this.postId,
    required this.content,
    required this.createdAt,
    this.postTitle,
    this.coverUrl,
    this.cityImageUrl,
    this.isReply = false,
    this.likeCount = 0,
  });

  final int id;
  final int postId;
  final String content;
  final DateTime createdAt;
  final String? postTitle;
  final String? coverUrl;
  final String? cityImageUrl;
  final bool isReply;
  final int likeCount;

  factory UserComment.fromMap(Map<String, dynamic> map) {
    final post = map['post'] as Map<String, dynamic>?;
    final city = post?['city'] as Map<String, dynamic>?;
    return UserComment(
      id: map['id'] as int,
      postId: map['post_id'] as int,
      content: map['content'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
      postTitle: post?['title'] as String?,
      coverUrl: post?['cover_url'] as String?,
      cityImageUrl: city?['image_url'] as String?,
      isReply: map['parent_id'] != null,
      likeCount: (map['like_count'] as num?)?.toInt() ?? 0,
    );
  }
}
