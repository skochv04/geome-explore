class PostComment {
  const PostComment({
    required this.id,
    required this.authorId,
    required this.content,
    required this.createdAt,
    this.authorName,
    this.authorAvatarUrl,
    this.updatedAt,
    this.parentId,
    this.replyToAuthorId,
    this.replyToName,
    this.likeCount = 0,
    this.likedByMe = false,
  });

  final int id;
  final String authorId;
  final String content;
  final DateTime createdAt;
  final String? authorName;
  final String? authorAvatarUrl;
  final DateTime? updatedAt;
  final int? parentId;
  final String? replyToAuthorId;
  final String? replyToName;
  final int likeCount;
  final bool likedByMe;

  bool get isEdited => updatedAt != null;

  bool get isReply => parentId != null;

  PostComment withLike(bool liked) => PostComment(
    id: id,
    authorId: authorId,
    content: content,
    createdAt: createdAt,
    authorName: authorName,
    authorAvatarUrl: authorAvatarUrl,
    updatedAt: updatedAt,
    parentId: parentId,
    replyToAuthorId: replyToAuthorId,
    replyToName: replyToName,
    likeCount: liked == likedByMe
        ? likeCount
        : liked
        ? likeCount + 1
        : (likeCount > 0 ? likeCount - 1 : 0),
    likedByMe: liked,
  );

  factory PostComment.fromMap(Map<String, dynamic> map) {
    final author = map['author'] as Map<String, dynamic>?;
    final replyTo = map['reply_to'] as Map<String, dynamic>?;
    return PostComment(
      id: map['id'] as int,
      authorId: map['author_id'] as String,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      authorName: author?['username'] as String?,
      authorAvatarUrl: author?['avatar_url'] as String?,
      updatedAt: map['updated_at'] == null
          ? null
          : DateTime.parse(map['updated_at'] as String),
      parentId: map['parent_id'] as int?,
      replyToAuthorId: map['reply_to_author_id'] as String?,
      replyToName: replyTo?['username'] as String?,
      likeCount: (map['like_count'] as num?)?.toInt() ?? 0,
      likedByMe: map['liked_by_me'] as bool? ?? false,
    );
  }
}
