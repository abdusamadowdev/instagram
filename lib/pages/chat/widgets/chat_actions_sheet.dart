// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МЕНЮИ ЧАТ (пахши дароз дар рӯйхати чатҳо).
// 📌 Ба боло часпонидан · 🔕 Хомӯш кардан · ✏ Лақаб · 🚫 Блок · 🗑 Нест кардан.
// Pin/Mute/Block/Лақаб танҳо дар ҳамин дастгоҳ (API нест), тарафи дигар намебинад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/view_models/chats_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

// ▶ МЕНЮРО МЕКУШОЯД ва амалро иҷро мекунад.
Future<void> showChatActions(
  BuildContext context,
  ChatsViewModel vm,
  ChatModel chat,
) async {
  final id = chat.chatId;
  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.l),
            child: Text(vm.nameFor(chat), style: AppTextStyles.title),
          ),
          _item(
            ctx,
            'pin',
            vm.isPinned(id) ? Icons.push_pin : Icons.push_pin_outlined,
            vm.isPinned(id) ? 'Аз боло гирифтан' : 'Ба боло часпонидан',
          ),
          _item(
            ctx,
            'mute',
            vm.isMuted(id)
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            vm.isMuted(id) ? 'Огоҳиро фаъол кардан' : 'Хомӯш кардан',
          ),
          _item(ctx, 'nick', Icons.edit_outlined, 'Лақаб'),
          _item(
            ctx,
            'block',
            Icons.block,
            vm.isBlocked(id) ? 'Аз блок баровардан' : 'Блок кардан',
            danger: !vm.isBlocked(id),
          ),
          _item(
            ctx,
            'delete',
            Icons.delete_outline,
            'Нест кардан',
            danger: true,
          ),
        ],
      ),
    ),
  );
  if (!context.mounted || action == null) return;
  switch (action) {
    case 'pin':
      await vm.togglePin(id);
    case 'mute':
      await vm.toggleMute(id);
    case 'nick':
      final name = await _askNickname(context, vm.nicknameOf(id) ?? '');
      if (name != null) await vm.setNickname(id, name);
    case 'block':
      if (!vm.isBlocked(id)) {
        final ok = await _confirm(
          context,
          'Блок кунем?',
          '${chat.userName} дар рӯйхат мемонад, вале огоҳӣ ва нахондаҳо '
              'нишон дода намешаванд (танҳо дар ҳамин дастгоҳ).',
          'Блок',
        );
        if (!ok) return;
      }
      await vm.toggleBlock(id);
    case 'delete':
      final ok = await _confirm(
        context,
        'Чатро нест кунем?',
        'Чат бо ${chat.userName} ва ҳамаи паёмҳо нест мешаванд.',
        'Нест кардан',
      );
      if (ok) await vm.deleteChat(id);
  }
}

Widget _item(
  BuildContext ctx,
  String value,
  IconData icon,
  String text, {
  bool danger = false,
}) {
  final color = danger ? AppColors.error : AppColors.textPrimary;
  return ListTile(
    leading: Icon(icon, color: color),
    title: Text(text, style: AppTextStyles.body.copyWith(color: color)),
    onTap: () => Navigator.pop(ctx, value),
  );
}

// ▶ Пурсиши «Ҳа / Не».
Future<bool> _confirm(
  BuildContext context,
  String title,
  String text,
  String yes,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title, style: AppTextStyles.title),
      content: Text(text, style: AppTextStyles.secondary),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Бекор'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            yes,
            style: AppTextStyles.body.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  return ok == true;
}

// ▶ Навиштани лақаб (холӣ → нест).
Future<String?> _askNickname(BuildContext context, String current) {
  final c = TextEditingController(text: current);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Лақаб', style: AppTextStyles.title),
      content: TextField(
        controller: c,
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Холӣ — номи аслӣ'),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Бекор'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, c.text),
          child: const Text('Сабт'),
        ),
      ],
    ),
  );
}
