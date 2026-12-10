// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЯК САТР ДАР РӮЙХАТИ ЧАТҲО: аватар · ном + охирин паём · вақт.
// Нахонда: ғафс + нуқта/рақам; 📌 pin, 🔕 mute, 🚫 block дар тарафи рост.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Як сатр: аватар | ном + охирин паём · вақт.
// ▶ САТРИ ЧАТ.
class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    required this.chat,
    required this.myId,
    required this.onTap,
    required this.onLongPress,
    this.name,
    this.unread = 0,
    this.pinned = false,
    this.muted = false,
    this.blocked = false,
  });

  /// Лақаб ё username.
  final String? name;

  /// Шумораи нахондаҳо: 1 — нуқтаи кабуд, 2+ — рақам.
  final int unread;
  final bool pinned;
  final bool muted;
  final bool blocked;

  final ChatModel chat;
  final String myId;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final last = chat.lastMessage;
    final preview = last == null
        ? 'Паём нест'
        : unread >= 2
        ? '${unread > 99 ? '99+' : unread} паёми нав'
        : last.preview(mine: last.userId == myId);
    final bold = unread > 0;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.l,
          vertical: AppSizes.s,
        ),
        child: Row(
          children: [
            AvatarView(image: chat.userImage, size: 56),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name ?? chat.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bold
                        ? AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          )
                        : AppTextStyles.body,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: bold
                              ? AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                )
                              : AppTextStyles.secondary,
                        ),
                      ),
                      if (last?.sentAt != null)
                        Text(
                          ' · ${timeAgo(last!.sentAt)}',
                          style: AppTextStyles.secondary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (pinned) _icon(Icons.push_pin),
            if (muted) _icon(Icons.notifications_off_outlined),
            if (blocked) _icon(Icons.block),
            // ▶ Нахонда: 1 — нуқтаи кабуд; 2+ — рақам дар доира.
            if (unread == 1)
              Container(
                margin: const EdgeInsets.only(left: AppSizes.s),
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              )
            else if (unread > 1)
              Container(
                margin: const EdgeInsets.only(left: AppSizes.s),
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: muted ? AppColors.textSecondary : AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  unread > 99 ? '99+' : '$unread',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _icon(IconData i) => Padding(
    padding: const EdgeInsets.only(left: AppSizes.s),
    child: Icon(i, size: 16, color: AppColors.textSecondary),
  );
}
