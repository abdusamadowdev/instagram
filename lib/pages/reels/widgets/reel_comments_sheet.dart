import 'package:flutter/material.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Варақаи «Комментарии» аз поён, мисли Instagram.
Future<void> showReelComments(
  BuildContext context, {
  required ReelModel reel,
  required Future<void> Function(String text) onSend,
  required Future<void> Function(ReelCommentModel comment) onLike,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) =>
        ReelCommentsSheet(reel: reel, onSend: onSend, onLike: onLike),
  );
}

class ReelCommentsSheet extends StatefulWidget {
  const ReelCommentsSheet({
    super.key,
    required this.reel,
    required this.onSend,
    required this.onLike,
  });

  final ReelModel reel;
  final Future<void> Function(String text) onSend;
  final Future<void> Function(ReelCommentModel comment) onLike;

  @override
  State<ReelCommentsSheet> createState() => _ReelCommentsSheetState();
}

class _ReelCommentsSheetState extends State<ReelCommentsSheet> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;
  String? _error;

  /// Ба кӣ ҷавоб медиҳем (`null` — шарҳи оддӣ).
  String? _replyTo;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// «Ответить»: майдон бо `@ном ` пур мешавад ва клавиатура мекушояд.
  void _reply(ReelCommentModel c) {
    final mention = '@${c.userName} ';
    setState(() => _replyTo = c.userName);
    _controller.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _focus.requestFocus();
  }

  void _cancelReply() {
    setState(() => _replyTo = null);
    _controller.clear();
  }

  Future<void> _like(ReelCommentModel c) async {
    final f = widget.onLike(c);
    setState(() {}); // ❤ фавран иваз шавад
    await f;
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.onSend(text);
      _controller.clear();
      _replyTo = null;
    } catch (e) {
      _error = 'Шарҳ фиристода нашуд';
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comments = widget.reel.comments;
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: media.size.height * 0.7,
        child: Column(
          children: [
            const SizedBox(height: AppSizes.s),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.m),
              child: Text('Комментарии', style: AppTextStyles.title),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Expanded(
              child: comments.isEmpty
                  ? Center(
                      child: Text(
                        'Комментариев пока нет.\nНачните переписку.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.secondary,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
                      itemCount: comments.length,
                      itemBuilder: (_, i) => _CommentTile(
                        comment: comments[i],
                        onLike: () => _like(comments[i]),
                        onReply: () => _reply(comments[i]),
                      ),
                    ),
            ),
            if (_replyTo != null)
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.only(left: AppSizes.l),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ответ @$_replyTo',
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.secondary,
                      ),
                    ),
                    IconButton(
                      onPressed: _cancelReply,
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ],
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.xs),
                child: Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ),
            const Divider(height: 1, color: AppColors.divider),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.m,
                  AppSizes.s,
                  AppSizes.s,
                  AppSizes.s,
                ),
                child: Row(
                  children: [
                    const AvatarView(image: '', size: AppSizes.avatarSmall),
                    const SizedBox(width: AppSizes.m),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        onSubmitted: (_) => _send(),
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          hintText: 'Добавьте комментарий...',
                          hintStyle: AppTextStyles.secondary,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                    _sending
                        ? const Padding(
                            padding: EdgeInsets.all(AppSizes.m),
                            child: SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : TextButton(
                            onPressed: _send,
                            child: Text(
                              'Опубликовать',
                              style: AppTextStyles.link,
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.onLike,
    required this.onReply,
  });

  final ReelCommentModel comment;
  final VoidCallback onLike;
  final VoidCallback onReply;

  /// `@ном` дар аввали ҷавоб бо ранги кабуд.
  InlineSpan _text() {
    final text = comment.text;
    if (!comment.isReply) return TextSpan(text: text, style: AppTextStyles.body);
    final space = text.indexOf(' ');
    final mention = space < 0 ? text : text.substring(0, space);
    return TextSpan(
      children: [
        TextSpan(
          text: mention,
          style: AppTextStyles.body.copyWith(color: AppColors.accent),
        ),
        TextSpan(
          text: space < 0 ? '' : text.substring(space),
          style: AppTextStyles.body,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        // Ҷавобҳо каме дарунтар, мисли Instagram.
        comment.isReply ? AppSizes.l + AppSizes.xl : AppSizes.l,
        AppSizes.s,
        AppSizes.xs,
        AppSizes.s,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvatarView(image: comment.userImage, size: AppSizes.avatarSmall),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: comment.userName,
                        style: AppTextStyles.username,
                      ),
                      TextSpan(
                        text: '  ${timeAgo(comment.date)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text.rich(_text()),
                const SizedBox(height: AppSizes.xs),
                GestureDetector(
                  onTap: onReply,
                  child: Text(
                    'Ответить',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // ❤ ва шумораи like зераш (мисли Instagram).
          GestureDetector(
            onTap: onLike,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 40,
              child: Column(
                children: [
                  const SizedBox(height: AppSizes.xs),
                  Icon(
                    comment.isLiked ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: comment.isLiked
                        ? AppColors.like
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    comment.likeCount > 0 ? '${comment.likeCount}' : '',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
