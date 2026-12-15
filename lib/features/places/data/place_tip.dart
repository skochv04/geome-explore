class PlaceTip {
  const PlaceTip({
    required this.postId,
    required this.postTitle,
    required this.text,
    this.authorId,
    this.authorName,
    this.authorAvatarUrl,
  });

  final int postId;
  final String postTitle;
  final String text;
  final String? authorId;
  final String? authorName;
  final String? authorAvatarUrl;

  static PlaceTip? fromStepRow(Map<String, dynamic> row) {
    final text = (row['description'] as String?)?.trim() ?? '';
    final post = row['post'] as Map<String, dynamic>?;
    if (text.isEmpty || post == null) return null;
    final author = post['author'] as Map<String, dynamic>?;
    return PlaceTip(
      postId: post['id'] as int,
      postTitle: post['title'] as String,
      text: text,
      authorId: post['author_id'] as String?,
      authorName: author?['username'] as String?,
      authorAvatarUrl: author?['avatar_url'] as String?,
    );
  }
}
