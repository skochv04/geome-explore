import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../shared/formatting.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/screens/login_screen.dart';
import '../data/comments_repository.dart';
import '../data/post_comment.dart';

class CommentsSection extends StatefulWidget {
  const CommentsSection({
    super.key,
    required this.postId,
    required this.currentUserId,
    this.repository,
    this.onCountChanged,
  });

  final int postId;
  final String? Function() currentUserId;
  final CommentsRepository? repository;
  final ValueChanged<int>? onCountChanged;

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final _input = TextEditingController();
  final _editInput = TextEditingController();
  late Future<List<PostComment>> _future = _load();
  List<PostComment> _comments = [];
  bool _sending = false;
  int? _editingId;
  bool _savingEdit = false;

  CommentsRepository get _repository =>
      widget.repository ?? CommentsRepository.instance;

  Future<List<PostComment>> _load() async {
    final comments = await _repository.getComments(widget.postId);
    if (mounted) _setComments(comments);
    return comments;
  }

  void _setComments(List<PostComment> comments) {
    setState(() => _comments = comments);
    widget.onCountChanged?.call(comments.length);
  }

  @override
  void dispose() {
    _input.dispose();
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
    setState(() => _sending = true);
    try {
      final comment = await _repository.addComment(widget.postId, text);
      if (!mounted) return;
      _input.clear();
      FocusScope.of(context).unfocus();
      _setComments([..._comments, comment]);
    } catch (e) {
      if (mounted) _showMessage(errorMessage(e));
    } finally {
      if (mounted) setState(() => _sending = false);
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete comment?'),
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
      _setComments([
        for (final item in _comments)
          if (item.id != comment.id) item,
      ]);
    } catch (e) {
      if (mounted) _showMessage(errorMessage(e));
    }
  }

  Future<void> _logIn() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const LoginScreen()));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.currentUserId();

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
            return Column(
              children: [
                for (final comment in _comments)
                  _CommentTile(
                    comment: comment,
                    isOwn: comment.authorId == userId,
                    editing: comment.id == _editingId,
                    editController: _editInput,
                    savingEdit: _savingEdit,
                    onEdit: () => _startEdit(comment),
                    onDelete: () => _delete(comment),
                    onCancelEdit: _cancelEdit,
                    onSaveEdit: () => _saveEdit(comment),
                  ),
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
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _input,
                  hint: 'Add a comment…',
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
                        tooltip: 'Send comment',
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
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onCancelEdit;
  final VoidCallback onSaveEdit;

  @override
  Widget build(BuildContext context) {
    final name = comment.authorName?.trim() ?? '';
    final time = [
      formatRelativeDate(comment.createdAt),
      if (comment.isEdited) 'edited',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            username: name,
            imageUrl: comment.authorAvatarUrl,
            size: 34,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: name.isEmpty ? 'Unknown user' : name,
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
                    if (isOwn && !editing)
                      SizedBox.square(
                        dimension: 28,
                        child: PopupMenuButton<_CommentAction>(
                          tooltip: 'Comment options',
                          padding: EdgeInsets.zero,
                          iconSize: 18,
                          icon: const Icon(
                            Icons.more_vert,
                            color: AppColors.gray,
                          ),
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
                ] else
                  Text(
                    comment.content,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.dark,
                      height: 1.4,
                    ),
                  ),
              ],
            ),
          ),
        ],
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
