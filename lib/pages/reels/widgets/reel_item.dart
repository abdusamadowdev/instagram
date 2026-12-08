import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/widgets/format_count.dart';
import 'package:team3/pages/reels/widgets/reel_player.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Як reel дар тамоми экран: видео + тугмаҳо дар рост + муаллиф ва матн дар поён.
class ReelItem extends StatefulWidget {
  const ReelItem({
    super.key,
    required this.reel,
    required this.isActive,
    required this.onLike,
    required this.onDoubleTapLike,
    required this.onComments,
    required this.onSave,
    required this.onFollow,
    required this.onShare,
    required this.onOpenProfile,
  });

  final ReelModel reel;
  final bool isActive;
  final VoidCallback onLike;
  final VoidCallback onDoubleTapLike;
  final VoidCallback onComments;
  final VoidCallback onSave;
  final VoidCallback onFollow;
  final VoidCallback onShare;
  final VoidCallback onOpenProfile;

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  bool _captionExpanded = false;

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;
    return Stack(
      fit: StackFit.expand,
      children: [
        ReelPlayer(
          file: reel.video,
          isActive: widget.isActive,
          onDoubleTap: widget.onDoubleTapLike,
        ),
        // Сояи поён, то матни сафед хонда шавад.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment(0, 0.2),
                colors: [AppColors.overlay, AppColors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          right: AppSizes.s,
          bottom: AppSizes.xl,
          child: _Actions(
            reel: reel,
            onLike: widget.onLike,
            onComments: widget.onComments,
            onShare: widget.onShare,
            onSave: widget.onSave,
          ),
        ),
        Positioned(
          left: AppSizes.l,
          right: 72,
          bottom: AppSizes.xl,
          child: _Info(
            reel: reel,
            expanded: _captionExpanded,
            onToggleCaption: () =>
                setState(() => _captionExpanded = !_captionExpanded),
            onFollow: widget.onFollow,
            onOpenProfile: widget.onOpenProfile,
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.reel,
    required this.onLike,
    required this.onComments,
    required this.onShare,
    required this.onSave,
  });

  final ReelModel reel;
  final VoidCallback onLike;
  final VoidCallback onComments;
  final VoidCallback onShare;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionButton(
          icon: reel.isLiked ? Icons.favorite : Icons.favorite_border,
          color: reel.isLiked ? AppColors.like : AppColors.onDark,
          label: formatCount(reel.likeCount),
          onTap: onLike,
        ),
        _ActionButton(
          icon: Icons.mode_comment_outlined,
          label: formatCount(reel.commentCount),
          onTap: onComments,
          mirror: true,
        ),
        _ActionButton(
          icon: Icons.send_outlined,
          onTap: onShare,
          rotate: -0.45,
        ),
        _ActionButton(
          icon: reel.isFavorite ? Icons.bookmark : Icons.bookmark_border,
          onTap: onSave,
        ),
        const SizedBox(height: AppSizes.xs),
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.onDark, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: AvatarView(image: reel.userImage, size: 26),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.label = '',
    this.color = AppColors.onDark,
    this.rotate = 0,
    this.mirror = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String label;
  final Color color;
  final double rotate;
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    Widget iconWidget = Icon(icon, color: color, size: 28);
    if (rotate != 0) {
      iconWidget = Transform.rotate(angle: rotate, child: iconWidget);
    }
    if (mirror) {
      iconWidget = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi),
        child: iconWidget,
      );
    }
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.l),
        child: SizedBox(
          width: 48,
          child: Column(
            children: [
              iconWidget,
              if (label.isNotEmpty) ...[
                const SizedBox(height: AppSizes.xs),
                Text(
                  label,
                  style: AppTextStyles.onDark.copyWith(
                    fontSize: 12,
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

class _Info extends StatelessWidget {
  const _Info({
    required this.reel,
    required this.expanded,
    required this.onToggleCaption,
    required this.onFollow,
    required this.onOpenProfile,
  });

  final ReelModel reel;
  final bool expanded;
  final VoidCallback onToggleCaption;
  final VoidCallback onFollow;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final caption = reel.content;
    final firstLine = caption.split('\n').first;
    final isLong = firstLine.length > 40 || caption.contains('\n');
    final shown = expanded || !isLong
        ? caption
        : (firstLine.length > 40 ? firstLine.substring(0, 40) : firstLine);
    final userStyle = AppTextStyles.onDark.copyWith(fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: onOpenProfile,
              child: AvatarView(
                image: reel.userImage,
                size: AppSizes.avatarSmall,
                hasStory: true,
              ),
            ),
            const SizedBox(width: AppSizes.m),
            Flexible(
              child: GestureDetector(
                onTap: onOpenProfile,
                child: Text(
                  reel.userName,
                  overflow: TextOverflow.ellipsis,
                  style: userStyle,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.m),
            if (reel.userId.isNotEmpty)
              GestureDetector(
                onTap: onFollow,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.m,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    border: Border.all(color: AppColors.onDark),
                  ),
                  child: Text(
                    reel.isFollowing ? 'Вы подписаны' : 'Подписаться',
                    style: userStyle.copyWith(fontSize: 13),
                  ),
                ),
              ),
          ],
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: AppSizes.m),
          GestureDetector(
            onTap: onToggleCaption,
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.onDark,
                children: [
                  TextSpan(text: shown),
                  if (!expanded && isLong)
                    TextSpan(
                      text: ' … ещё',
                      style: AppTextStyles.onDark.copyWith(
                        color: AppColors.storySeen,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSizes.m),
        Row(
          children: [
            const Icon(Icons.music_note, color: AppColors.onDark, size: 14),
            const SizedBox(width: AppSizes.xs),
            Flexible(
              child: Text(
                '${reel.userName} · Оригинальное аудио',
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.onDark.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
