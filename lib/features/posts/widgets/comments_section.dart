import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/screens/login_screen.dart';
import '../../users/screens/user_profile_screen.dart';
import '../data/comments_repository.dart';
import '../data/post_comment.dart';

class CommentsSection extends StatefulWidget {
  const CommentsSection({
    super.key,
    required this.postId,
    required this.currentUserId,
    this.repository,
    this.onCountChanged,
    this.focusCommentId,
  });

  final int postId;
  final int? focusCommentId;
  final String? Function() currentUserId;
  final CommentsRepository? repository;
  final ValueChanged<int>? onCountChanged;

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  final _editInput = TextEditingController();
  late Future<List<PostComment>> _future = _load();
  List<PostComment> _comments = [];
  bool _sending = false;
  int? _editingId;
  bool _savingEdit = false;
  PostComment? _replyTo;
  final _expanded = <int>{};
  final _liking = <int>{};
  final _focusKey = GlobalKey();
  bool _focusHandled = false;
  bool _highlighted = false;
  Timer? _highlightTimer;

  CommentsRepository get _repository =>
      widget.repository ?? CommentsRepository.instance;

  Future<List<PostComment>> _load() async {
    final comments = await _repository.getComments(widget.postId);
    if (mounted) {
      _setComments(comments);
      _focusComment(comments);
    }
    return comments;
  }

  void _focusComment(List<PostComment> comments) {
    final id = widget.focusCommentId;
    if (_focusHandled || id == null) return;
    _focusHandled = true;
    final index = comments.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final parentId = comments[index].parentId;
    setState(() {
      if (parentId != null) _expanded.add(parentId);
      _highlighted = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _focusKey.currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(
        target,
        alignment: 0.3,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
    _highlightTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _highlighted = false);
    });
  }

  void _setComments(List<PostComment> comments) {
    setState(() => _comments = comments);
    widget.onCountChanged?.call(comments.length);
  }

  void _replace(int id, PostComment Function(PostComment) update) {
    setState(() {
      _comments = [
        for (final item in _comments) item.id == id ? update(item) : item,
      ];
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _input.dispose();
    _inputFocus.dispose();
    _editInput.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _isValid(String text) {
    if (text.isEmpty) return false;
    if (text.length > CommentsRepository.maxLength) {
      _showMessage(
        'A comment can have up to ${CommentsRepository.maxLength} characters.',
      );
      return false;
    }
    return true;
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (_sending || !_isValid(text)) return;
    final target = _replyTo;
    final parentId = target == null ? null : target.parentId ?? target.id;
    final mention =
        target != null &&
            target.isReply &&
            target.authorId != widget.currentUserId()
        ? target.authorId
        : null;
    setState(() => _sending = true);
    try {
      final comment = await _repository.addComment(
        widget.postId,
        text,
        parentId: parentId,
        replyToAuthorId: mention,
      );
      if (!mounted) return;
      _input.clear();
      FocusScope.of(context).unfocus();
      _replyTo = null;
      if (parentId != null) _expanded.add(parentId);
      _setComments([..._comments, comment]);
    } catch (e) {
      if (mounted) _showMessage(errorMessage(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startReply(PostComment comment) {
    if (widget.currentUserId() == null) {
      _logIn();
      return;
    }
    setState(() {
      _replyTo = comment;
      _editingId = null;
    });
    _inputFocus.requestFocus();
  }

  void _cancelReply() => setState(() => _replyTo = null);

  Future<void> _toggleLike(PostComment comment) async {
    if (widget.currentUserId() == null) {
      await _logIn();
      return;
    }
    if (!_liking.add(comment.id)) return;
    final liked = !comment.likedByMe;
    _replace(comment.id, (item) => item.withLike(liked));
    try {
      await _repository.setLiked(comment.id, liked);
    } catch (e) {
      if (!mounted) return;
      _replace(comment.id, (item) => item.withLike(!liked));
      _showMessage(errorMessage(e));
    } finally {
      _liking.remove(comment.id);
    }
  }

  void _startEdit(PostComment comment) {
    _editInput.text = comment.content;
    setState(() => _editingId = comment.id);
  }

  void _cancelEdit() => setState(() => _editingId = null);

  Future<void> _saveEdit(PostComment comment) async {
    final text = _editInput.text.trim();
    if (_savingEdit || !_isValid(text)) return;
    if (text == comment.content) {
      _cancelEdit();
      return;
    }
    setState(() => _savingEdit = true);
    try {
      final updated = await _repository.updateComment(comment.id, text);
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      _editingId = null;
      _setComments([
        for (final item in _comments) item.id == comment.id ? updated : item,
      ]);
    } catch (e) {
      if (mounted) _showMessage(errorMessage(e));
    } finally {
      if (mounted) setState(() => _savingEdit = false);
    }
  }

  Future<void> _delete(PostComment comment) async {
    final hasReplies = _comments.any((item) => item.parentId == comment.id);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete comment?'),
        content: hasReplies
            ? const Text('Replies to it will be deleted too.')
            : null,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _repository.deleteComment(comment.id);
      if (!mounted) return;
      final target = _replyTo;
      if (target != null &&
          (target.id == comment.id || target.parentId == comment.id)) {
        _replyTo = null;
      }
      _setComments([
        for (final item in _comments)
          if (item.id != comment.id && item.parentId != comment.id) item,
      ]);
    } catch (e) {
      if (mounted) _showMessage(errorMessage(e));
    }
  }

  Future<void> _logIn() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
    if (!mounted) return;
    setState(() {
      if (widget.currentUserId() != null) _future = _load();
    });
  }

  Widget _tile(PostComment comment, String? userId) {
    final tile = _commentTile(comment, userId);
    if (comment.id != widget.focusCommentId) return tile;
    return AnimatedContainer(
      key: _focusKey,
      duration: const Duration(milliseconds: 600),
      decoration: BoxDecoration(
        color: _highlighted
            ? AppColors.lightBlue
            : AppColors.lightBlue.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: tile,
    );
  }

  Widget _commentTile(PostComment comment, String? userId) => _CommentTile(
    comment: comment,
    isOwn: comment.authorId == userId,
    editing: comment.id == _editingId,
    editController: _editInput,
    savingEdit: _savingEdit,
    onReply: () => _startReply(comment),
    onLike: () => _toggleLike(comment),
    onEdit: () => _startEdit(comment),
    onDelete: () => _delete(comment),
    onCancelEdit: _cancelEdit,
    onSaveEdit: () => _saveEdit(comment),
  );

  Widget _thread(PostComment root, List<PostComment> replies, String? userId) {
    final expanded = _expanded.contains(root.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tile(root, userId),
        if (replies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (expanded)
                  for (final reply in replies) _tile(reply, userId),
                _ThreadToggle(
                  label: expanded
                      ? 'Hide replies'
                      : replies.length == 1
                      ? 'View 1 reply'
                      : 'View ${replies.length} replies',
                  onTap: () => setState(() {
                    if (!_expanded.remove(root.id)) _expanded.add(root.id);
                  }),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.currentUserId();
    final replyTo = _replyTo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: 'Comments',
            style: AppTextStyles.heading.copyWith(color: AppColors.dark),
            children: [
              if (_comments.isNotEmpty)
                TextSpan(
                  text: ' · ${_comments.length}',
                  style: AppTextStyles.heading.copyWith(
                    color: AppColors.gray,
                    fontWeight: FontWeight.w400,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FutureBuilder<List<PostComment>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      'Could not load comments.',
                      style: AppTextStyles.body.copyWith(color: AppColors.gray),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _future = _load()),
                    child: const Text('Try again'),
                  ),
                ],
              );
            }
            if (_comments.isEmpty) {
              return Text(
                'No comments yet. Be the first to share your thoughts.',
                style: AppTextStyles.body.copyWith(color: AppColors.gray),
              );
            }
            final ids = {for (final item in _comments) item.id};
            final roots = <PostComment>[];
            final replies = <int, List<PostComment>>{};
            for (final item in _comments) {
              final parentId = item.parentId;
              if (parentId != null && ids.contains(parentId)) {
                replies.putIfAbsent(parentId, () => []).add(item);
              } else {
                roots.add(item);
              }
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final root in roots)
                  _thread(root, replies[root.id] ?? const [], userId),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        if (userId == null)
          AppButton(
            label: 'Log in to comment',
            icon: Icons.login,
            variant: AppButtonVariant.secondary,
            onPressed: _logIn,
          )
        else ...[
          if (replyTo != null)
            _ReplyBanner(
              name: _displayName(replyTo.authorName),
              onCancel: _cancelReply,
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _input,
                  focusNode: _inputFocus,
                  hint: replyTo == null ? 'Add a comment…' : 'Add a reply…',
                  minLines: 1,
                  maxLines: 4,
                  bottomSpacing: 0,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox.square(
                dimension: 40,
                child: _sending
                    ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton.filled(
                        tooltip: replyTo == null
                            ? 'Send comment'
                            : 'Send reply',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                        ),
                        iconSize: 18,
                        icon: const Icon(Icons.send),
                        onPressed: _send,
                      ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

String _displayName(String? name) {
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? 'Unknown user' : trimmed;
}

class _ReplyBanner extends StatelessWidget {
  const _ReplyBanner({required this.name, required this.onCancel});

  final String name;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.reply, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Replying to ',
                children: [
                  TextSpan(
                    text: name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              style: AppTextStyles.caption.copyWith(color: AppColors.dark),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            tooltip: 'Cancel reply',
            iconSize: 16,
            visualDensity: VisualDensity.compact,
            color: AppColors.gray,
            icon: const Icon(Icons.close),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _ThreadToggle extends StatelessWidget {
  const _ThreadToggle({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 2, 8, 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 24, height: 1, color: AppColors.lightGray),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.gray,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _CommentAction { edit, delete }

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.isOwn,
    required this.editing,
    required this.editController,
    required this.savingEdit,
    required this.onReply,
    required this.onLike,
    required this.onEdit,
    required this.onDelete,
    required this.onCancelEdit,
    required this.onSaveEdit,
  });

  final PostComment comment;
  final bool isOwn;
  final bool editing;
  final TextEditingController editController;
  final bool savingEdit;
  final VoidCallback onReply;
  final VoidCallback onLike;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onCancelEdit;
  final VoidCallback onSaveEdit;

  @override
  Widget build(BuildContext context) {
    final name = comment.authorName?.trim() ?? '';
    final mention = comment.replyToName?.trim() ?? '';
    final time = [
      formatRelativeDate(comment.createdAt),
      if (comment.isEdited) 'edited',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => UserProfileScreen.open(context, comment.authorId),
            child: UserAvatar(
              username: name,
              imageUrl: comment.authorAvatarUrl,
              size: comment.isReply ? 26 : 34,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            UserProfileScreen.open(context, comment.authorId),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: _displayName(name),
                                style: AppTextStyles.bodySemiBold.copyWith(
                                  color: AppColors.dark,
                                ),
                              ),
                              TextSpan(
                                text: '  $time',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.gray,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (isOwn && !editing)
                      SizedBox.square(
                        dimension: 28,
                        child: PopupMenuButton<_CommentAction>(
                          tooltip: 'Comment options',
                          padding: EdgeInsets.zero,
                          iconSize: 18,
                          icon: Icon(Icons.more_vert, color: AppColors.gray),
                          onSelected: (action) => switch (action) {
                            _CommentAction.edit => onEdit(),
                            _CommentAction.delete => onDelete(),
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: _CommentAction.edit,
                              child: _MenuRow(
                                icon: Icons.edit_outlined,
                                label: 'Edit',
                              ),
                            ),
                            PopupMenuItem(
                              value: _CommentAction.delete,
                              child: _MenuRow(
                                icon: Icons.delete_outline,
                                label: 'Delete',
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                if (editing) ...[
                  const SizedBox(height: 4),
                  AppTextField(
                    controller: editController,
                    minLines: 1,
                    maxLines: 6,
                    bottomSpacing: 4,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: savingEdit ? null : onCancelEdit,
                        child: const Text('Cancel'),
                      ),
                      savingEdit
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : TextButton(
                              onPressed: onSaveEdit,
                              child: const Text('Save'),
                            ),
                    ],
                  ),
                ] else ...[
                  Text.rich(
                    TextSpan(
                      children: [
                        if (mention.isNotEmpty)
                          TextSpan(
                            text: '@$mention ',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        TextSpan(text: comment.content),
                      ],
                    ),
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.dark,
                      height: 1.4,
                    ),
                  ),
                  Row(
                    children: [
                      InkWell(
                        onTap: onReply,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 6, 8, 6),
                          child: Text(
                            'Reply',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.gray,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      _LikeButton(
                        liked: comment.likedByMe,
                        count: comment.likeCount,
                        onTap: onLike,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LikeButton extends StatelessWidget {
  const _LikeButton({
    required this.liked,
    required this.count,
    required this.onTap,
  });

  final bool liked;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: liked ? 'Unlike comment' : 'Like comment',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                liked ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: liked ? AppColors.primary : AppColors.gray,
              ),
              if (count > 0) ...[
                const SizedBox(width: 4),
                Text(
                  formatCount(count),
                  style: AppTextStyles.caption.copyWith(
                    color: liked ? AppColors.primary : AppColors.gray,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? AppColors.dark;
    return Row(
      children: [
        Icon(icon, size: 18, color: foreground),
        const SizedBox(width: 10),
        Text(label, style: AppTextStyles.body.copyWith(color: foreground)),
      ],
    );
  }
}
