// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ПОСТ/REEL-И ФИРИСТОДАШУДА дар экрани пурра (мисли Instagram).
// Reel — видео дар тамоми экран бо овоз; пост — суратҳо (варақ задан, «1/2»).
// Рост: ♡ 💬 ➤ 🔖 · Поён: аватар + ном + матн · Майдони «Ҷавоб» + ❤️😂😮.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/models/shared_post.dart';
import 'package:team3/pages/chat/widgets/shared_post_card.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/media_view.dart';
import 'package:team3/shared/widgets/share_sheet.dart';
import 'package:team3/shared/widgets/video_view.dart';

class SharedPostView extends StatefulWidget {
  const SharedPostView({
    super.key,
    required this.postId,
    required this.reel,
    required this.chatId,
  });

  final int postId;
  final bool reel;
  final int chatId;

  @override
  State<SharedPostView> createState() => _SharedPostViewState();
}

class _SharedPostViewState extends State<SharedPostView> {
  late final Future<SharedPost?> _future = SharedPost.load(
    widget.postId,
    fresh: true,
  );
  final _reply = TextEditingController();
  int _page = 0;
  bool _sending = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );

  // ▶ ҶАВОБ (матн ё emoji) → паём дар ҳамон чат.
  Future<void> _send(String text) async {
    final t = text.trim();
    if (t.isEmpty || _sending) return;
    setState(() => _sending = true);
    final ok = await SharedPost.reply(widget.chatId, t);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _reply.clear();
      FocusScope.of(context).unfocus();
      _toast('Фиристода шуд');
    } else {
      _toast('Фиристода нашуд');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: FutureBuilder<SharedPost?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.onDark),
            );
          }
          final p = snap.data;
          if (p == null) {
            return SafeArea(
              child: Column(
                children: [
                  Align(alignment: Alignment.centerLeft, child: _back()),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Пост дастрас нест',
                        style: AppTextStyles.onDark,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      widget.reel ? _reelMedia(p) : _postMedia(p),
                      // Сояи поён, то матн хонда шавад.
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(0, 0.3),
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.transparent,
                                AppColors.dark.withValues(alpha: 0.87),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(top: 0, left: 0, right: 0, child: _top(p)),
                      Positioned(
                        right: AppSizes.xs,
                        bottom: AppSizes.l,
                        child: _actions(p),
                      ),
                      Positioned(
                        left: AppSizes.l,
                        right: 72,
                        bottom: AppSizes.l,
                        child: _info(p),
                      ),
                    ],
                  ),
                ),
                _replyBar(p),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _back() => IconButton(
    icon: const Icon(Icons.arrow_back, color: AppColors.onDark),
    onPressed: () => Navigator.pop(context),
  );

  // ▶ БОЛО: ← · (пост: аватар, ном, вақт; reel: «Reels») · «1/2».
  Widget _top(SharedPost p) => Row(
    children: [
      _back(),
      if (widget.reel)
        const Text(
          'Reels',
          style: TextStyle(
            color: AppColors.onDark,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        )
      else ...[
        AvatarView(image: p.userImage, size: 32),
        const SizedBox(width: AppSizes.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.userName,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.onDark.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (p.createdAt != null)
                Text(
                  timeAgoLong(p.createdAt),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onDark.withValues(alpha: 0.60),
                  ),
                ),
            ],
          ),
        ),
      ],
      const Spacer(),
      if (!widget.reel && p.files.length > 1)
        Container(
          margin: const EdgeInsets.only(right: AppSizes.m),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.dark.withValues(alpha: 0.54),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${_page + 1}/${p.files.length}',
            style: AppTextStyles.caption.copyWith(color: AppColors.onDark),
          ),
        ),
    ],
  );

  // ▶ REEL: видео дар тамоми экран, бо овоз; зарба — таваққуф.
  Widget _reelMedia(SharedPost p) {
    final f = p.firstFile;
    if (ApiConfig.isVideo(f) || !looksLikeImage(f)) {
      return VideoView(key: ValueKey(f), file: f, muted: false);
    }
    return MediaView(file: f, fit: BoxFit.contain);
  }

  // ▶ ПОСТ: суратҳо бо варақ задан + нуқтаҳо.
  Widget _postMedia(SharedPost p) => Column(
    children: [
      Expanded(
        child: PageView.builder(
          itemCount: p.files.isEmpty ? 1 : p.files.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (context, i) => Center(
            child: MediaView(
              file: p.files.isEmpty ? '' : p.files[i],
              fit: BoxFit.contain,
              muted: false,
            ),
          ),
        ),
      ),
      if (p.files.length > 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 120, top: AppSizes.s),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < p.files.length; i++)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _page
                        ? AppColors.onDark
                        : AppColors.onDark.withValues(alpha: 0.38),
                  ),
                ),
            ],
          ),
        ),
    ],
  );

  // ▶ РОСТ: ♡ 💬 ➤ 🔖.
  Widget _actions(SharedPost p) {
    Widget button(
      IconData icon,
      String? count,
      VoidCallback onTap, {
      Color color = AppColors.onDark,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.m),
      child: Column(
        children: [
          IconButton(
            icon: Icon(icon, color: color, size: 30),
            onPressed: onTap,
          ),
          if (count != null)
            Text(
              count,
              style: AppTextStyles.caption.copyWith(color: AppColors.onDark),
            ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(
          p.isLiked ? Icons.favorite : Icons.favorite_border,
          '${p.likeCount}',
          () async {
            final f = p.toggleLike();
            setState(() {});
            await f;
            if (mounted) setState(() {});
          },
          color: p.isLiked ? AppColors.like : AppColors.onDark,
        ),
        button(
          Icons.mode_comment_outlined,
          '${p.commentCount}',
          () => Navigator.pushNamed(
            context,
            AppRoutes.postDetails,
            arguments: p.id,
          ),
        ),
        button(
          Icons.send_outlined,
          null,
          () => showShareSheet(context, postId: p.id, reel: widget.reel),
        ),
        button(
          p.isFavorite ? Icons.bookmark : Icons.bookmark_border,
          null,
          () async {
            final f = p.toggleFavorite();
            setState(() {});
            await f;
            if (mounted) setState(() {});
          },
        ),
      ],
    );
  }

  // ▶ ПОЁН: аватар + ном (+ профил) ва матни пост.
  Widget _info(SharedPost p) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      GestureDetector(
        onTap: p.userId.isEmpty
            ? null
            : () => Navigator.pushNamed(
                context,
                AppRoutes.profile,
                arguments: p.userId,
              ),
        child: Row(
          children: [
            AvatarView(image: p.userImage, size: 36),
            const SizedBox(width: AppSizes.s),
            Flexible(
              child: Text(
                p.userName,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.onDark.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      if (p.content.isNotEmpty) ...[
        const SizedBox(height: AppSizes.s),
        Text(
          p.content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.onDark,
        ),
      ],
    ],
  );

  // ▶ МАЙДОНИ ҶАВОБ + ❤️ 😂 😮.
  Widget _replyBar(SharedPost p) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSizes.m,
      AppSizes.s,
      AppSizes.s,
      AppSizes.s,
    ),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: _reply,
            style: const TextStyle(color: AppColors.onDark),
            cursorColor: AppColors.onDark,
            textInputAction: TextInputAction.send,
            onSubmitted: _send,
            decoration: InputDecoration(
              hintText: 'Ҷавоб...',
              hintStyle: TextStyle(
                color: AppColors.onDark.withValues(alpha: 0.54),
              ),
              isDense: true,
              filled: true,
              fillColor: AppColors.onDark.withValues(alpha: 0.12),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.l,
                vertical: AppSizes.m,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
              suffixIcon: _sending
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onDark,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        for (final e in const ['❤️', '😂', '😮'])
          GestureDetector(
            onTap: () => _send(e),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(e, style: const TextStyle(fontSize: 24)),
            ),
          ),
      ],
    ),
  );
}
