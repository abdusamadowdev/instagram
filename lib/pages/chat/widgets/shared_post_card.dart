// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: КОРТИ ПОСТ / REEL дар чат (мисли Instagram).
// Reel — корти сиёҳи амудӣ: ном дар боло, видео (бе овоз) дар мобайн, ▶, 🎬.
// Пост — корт: сарлавҳа (аватар + ном), сурат, «ном матн» дар поён.
// Пахш → SharedPostView (экрани пурра, мисли Instagram).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/models/shared_post.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/media_view.dart';
import 'package:team3/shared/widgets/video_view.dart';

/// Сурат аст (на видео)? Сервер баъзан номро бе васеъшавӣ медиҳад.
bool looksLikeImage(String f) => const [
  '.jpg',
  '.jpeg',
  '.png',
  '.gif',
  '.webp',
  '.bmp',
].any(f.toLowerCase().split('?').first.endsWith);

/// ▶ КОРТИ ПОСТ / REEL.
class SharedPostCard extends StatefulWidget {
  const SharedPostCard({
    super.key,
    required this.postId,
    required this.reel,
    required this.chatId,
    required this.onLongPress,
  });

  final int postId;
  final bool reel;

  /// Барои майдони «Ҷавоб» дар саҳифаи пурра.
  final int chatId;
  final VoidCallback onLongPress;

  @override
  State<SharedPostCard> createState() => _SharedPostCardState();
}

class _SharedPostCardState extends State<SharedPostCard> {
  late Future<SharedPost?> _future = SharedPost.load(widget.postId);

  @override
  void didUpdateWidget(SharedPostCard old) {
    super.didUpdateWidget(old);
    if (old.postId != widget.postId) {
      _future = SharedPost.load(widget.postId);
    }
  }

  void _open() => Navigator.pushNamed(
    context,
    AppRoutes.sharedPost,
    arguments: (
      postId: widget.postId,
      reel: widget.reel,
      chatId: widget.chatId,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * (widget.reel ? 0.5 : 0.7);
    return GestureDetector(
      onTap: _open,
      onLongPress: widget.onLongPress,
      child: Container(
        width: width,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: widget.reel ? AppColors.dark : AppColors.bubbleOther,
          borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
        ),
        child: FutureBuilder<SharedPost?>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return AspectRatio(
                aspectRatio: widget.reel ? 9 / 16 : 4 / 5,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: widget.reel ? AppColors.onDark : null,
                  ),
                ),
              );
            }
            final p = snap.data;
            if (p == null) {
              return Padding(
                padding: const EdgeInsets.all(AppSizes.l),
                child: Row(
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      color: widget.reel ? AppColors.onDark : null,
                    ),
                    const SizedBox(width: AppSizes.s),
                    Expanded(
                      child: Text(
                        'Пост дастрас нест',
                        style: widget.reel
                            ? AppTextStyles.onDark
                            : AppTextStyles.secondary,
                      ),
                    ),
                  ],
                ),
              );
            }
            return widget.reel ? _reel(p) : _post(p);
          },
        ),
      ),
    );
  }

  Widget _header(SharedPost p, {required bool onDark}) => Row(
    children: [
      AvatarView(image: p.userImage, size: 28),
      const SizedBox(width: AppSizes.s),
      Expanded(
        child: Text(
          p.userName,
          overflow: TextOverflow.ellipsis,
          style: onDark
              ? AppTextStyles.onDark.copyWith(fontWeight: FontWeight.w600)
              : AppTextStyles.username,
        ),
      ),
    ],
  );

  // ▶ REEL: заминаи сиёҳ, ном дар боло, видео дар мобайн (бе буридан), ▶, 🎬.
  Widget _reel(SharedPost p) => AspectRatio(
    aspectRatio: 9 / 16,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (ApiConfig.isVideo(p.firstFile) || !looksLikeImage(p.firstFile))
          VideoView(
            key: ValueKey(p.firstFile),
            file: p.firstFile,
            fit: BoxFit.contain,
            muted: true,
            interactive: false,
          )
        else
          MediaView(file: p.firstFile, fit: BoxFit.contain),
        Positioned(
          left: AppSizes.s,
          right: AppSizes.s,
          top: AppSizes.s,
          child: _header(p, onDark: true),
        ),
        Center(
          child: Icon(
            Icons.play_arrow_rounded,
            size: 56,
            color: AppColors.onDark.withValues(alpha: 0.70),
          ),
        ),
        const Positioned(
          left: AppSizes.s,
          bottom: AppSizes.s,
          child: Icon(Icons.smart_display_outlined, color: AppColors.onDark),
        ),
      ],
    ),
  );

  // ▶ ПОСТ: сарлавҳа, сурат, «ном матн».
  Widget _post(SharedPost p) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        child: _header(p, onDark: false),
      ),
      AspectRatio(
        aspectRatio: 4 / 5,
        child: MediaView(file: p.firstFile, interactive: false),
      ),
      if (p.content.isNotEmpty)
        Padding(
          padding: const EdgeInsets.all(AppSizes.m),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${p.userName} ', style: AppTextStyles.username),
                TextSpan(text: p.content, style: AppTextStyles.body),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
  );
}
