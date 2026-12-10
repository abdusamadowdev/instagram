// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҲУБОБИ ПАЁМ (матн ё сурат) + реаксияҳо дар поён.
// TimeDivider — сатри сана/вақт байни паёмҳо.
// Болои ҳубоб: «Фиристодашуда» (forward) ва иқтибоси ҷавоб (reply).
// TypingBubble — «•••» вақте ҳамсуҳбат менависад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/pages/chat/widgets/shared_post_card.dart';
import 'package:team3/pages/chat/widgets/voice_bubble.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Ҳубоби паём: матн ё сурат, реаксияҳо дар поён.
/// Пахши дароз → [onLongPress] (реаксия, нусха, бекор кардан).
// ▶ ҲУБОБИ ПАЁМ.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.showAvatar,
    required this.reactions,
    required this.onLongPress,
    required this.onImageTap,
    this.chatId = 0,
  });

  /// Барои корти пост/reel (ҷавоб аз саҳифаи пурра ба ҳамин чат).
  final int chatId;

  final MessageModel message;
  final bool mine;

  /// Аватар танҳо дар охирин паёми пайдарпайи ҳамсуҳбат.
  final bool showAvatar;

  /// emoji-ҳои реаксия (аз ҳар корбар як).
  final List<String> reactions;
  final VoidCallback onLongPress;
  final VoidCallback onImageTap;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final maxW = MediaQuery.sizeOf(context).width * 0.7;
    final bubble = GestureDetector(
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress,
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          // ▶ «Фиристодашуда» (forward) дар болои ҳубоб.
          if (m.isForwarded)
            Padding(
              padding: const EdgeInsets.only(bottom: 2, left: 4, right: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shortcut,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    mine ? 'Шумо фиристодед' : 'Фиристодашуда',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          // ▶ Иқтибоси ҷавоб (reply) дар болои ҳубоб.
          if (m.replyTo != null)
            Container(
              constraints: BoxConstraints(maxWidth: maxW),
              margin: const EdgeInsets.only(bottom: 2),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.m,
                vertical: AppSizes.s,
              ),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                border: const Border(
                  left: BorderSide(color: AppColors.textSecondary, width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.replyTo!.user.isEmpty
                        ? 'Ҷавоб'
                        : 'Ҷавоб ба ${m.replyTo!.user}',
                    style: AppTextStyles.caption,
                  ),
                  Text(
                    m.replyTo!.quote,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.secondary,
                  ),
                ],
              ),
            ),
          // ▶ Пост / reel-и фиристодашуда → корт.
          if (m.isShare)
            SharedPostCard(
              postId: m.sharePostId!,
              reel: m.shareIsReel,
              chatId: chatId,
              onLongPress: onLongPress,
            )
          else if (m.isVoice)
            VoiceBubble(
              file: m.file,
              seconds: m.voiceSeconds,
              mine: mine,
              onLongPress: onLongPress,
            )
          else if (m.hasFile && m.isImage)
            GestureDetector(
              onTap: onImageTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                // Бе буридан: сурат бо таносуби аслии худ (дароз — дароз).
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxW,
                    maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                  ),
                  child: NetworkImageView(image: m.file, fit: BoxFit.contain),
                ),
              ),
            )
          else if (m.hasFile)
            _box(
              maxW,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.attach_file,
                    size: 18,
                    color: mine ? AppColors.onDark : AppColors.textPrimary,
                  ),
                  const SizedBox(width: AppSizes.xs),
                  Flexible(
                    child: Text(
                      m.file,
                      overflow: TextOverflow.ellipsis,
                      style: mine ? AppTextStyles.onDark : AppTextStyles.body,
                    ),
                  ),
                ],
              ),
            ),
          if (m.body.isNotEmpty && !m.isShare) ...[
            if (m.hasFile) const SizedBox(height: AppSizes.xs),
            _box(
              maxW,
              Text(
                m.body,
                style: mine ? AppTextStyles.onDark : AppTextStyles.body,
              ),
            ),
          ],
          if (reactions.isNotEmpty)
            Transform.translate(
              offset: const Offset(0, -6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.s,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  reactions.length > 1
                      ? '${reactions.toSet().join()} ${reactions.length}'
                      : reactions.first,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine)
            SizedBox(
              width: AppSizes.avatarSmall,
              child: showAvatar
                  ? AvatarView(image: m.userImage, size: 28)
                  : null,
            ),
          if (!mine) const SizedBox(width: AppSizes.s),
          Flexible(child: bubble),
        ],
      ),
    );
  }

  // ▶ Қуттии ранга (кабуд — ман, хокистарӣ — ӯ).
  Widget _box(double maxW, Widget child) => Container(
    constraints: BoxConstraints(maxWidth: maxW),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.m + 2,
      vertical: AppSizes.s + 2,
    ),
    decoration: BoxDecoration(
      color: mine ? AppColors.bubbleMine : AppColors.bubbleOther,
      borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
    ),
    child: child,
  );
}

/// Сатри мобайнӣ бо сана/вақт (агар байни паёмҳо > 15 дақ гузашта бошад).
// ▶ САТРИ САНА/ВАҚТ.
class TimeDivider extends StatelessWidget {
  const TimeDivider(this.date, {super.key});

  final DateTime date;

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEPT',
    'OCT',
    'NOV',
    'DEC',
  ];

  static const _days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hm =
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    final sameDay =
        now.year == date.year && now.month == date.month && now.day == date.day;
    // Мисли Instagram: «19:31», «SUN 19:31», «21 SEPT, 20:54».
    final thisWeek = now.difference(date).inDays < 7;
    final text = sameDay
        ? hm
        : thisWeek
        ? '${_days[date.weekday - 1]} $hm'
        : '${date.day} ${_months[date.month - 1]}, $hm';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.m),
      child: Center(child: Text(text, style: AppTextStyles.caption)),
    );
  }
}

// ▶ «•••» — ҳамсуҳбат менависад (се нуқтаи ҷаҳанда).
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key, required this.image});

  final String? image;

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AvatarView(image: widget.image, size: 28),
          const SizedBox(width: AppSizes.s),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.l,
              vertical: AppSizes.m,
            ),
            decoration: BoxDecoration(
              color: AppColors.bubbleOther,
              borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
            ),
            child: AnimatedBuilder(
              animation: _a,
              builder: (_, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Transform.translate(
                      offset: Offset(
                        0,
                        -3 *
                            (((_a.value * 3 - i) % 3) < 1
                                ? 1 - ((_a.value * 3 - i) % 3 - 0.5).abs() * 2
                                : 0),
                      ),
                      child: Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: const BoxDecoration(
                          color: AppColors.textSecondary,
                          shape: BoxShape.circle,
                        ),
                      ),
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
