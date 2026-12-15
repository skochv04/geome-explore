class PostComment {
  const PostComment({
    required this.id,
    required this.authorId,
    required this.content,
    required this.createdAt,
    this.authorName,
    this.authorAvatarUrl,
    this.updatedAt,
  });

  final int id;
  final String authorId;
  final String content;
  final DateTime createdAt;
  final String? authorName;
  final String? authorAvatarUrl;
  final DateTime? updatedAt;

  bool get isEdited => updatedAt != null;

  factory PostComment.fromMap(Map<String, dynamic> map) {
    final author = map['author'] as Map<String, dynamic>?;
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
    );
  }
}
