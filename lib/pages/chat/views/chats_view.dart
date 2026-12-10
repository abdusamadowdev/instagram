// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ РӮЙХАТИ ЧАТҲО (Direct).
// Боло: номи ман + ✎ «Паёми нав» → ҷустуҷӯ → «Паёмҳо» → рӯйхат.
// Пахш → чат; пахши дароз → нест кардани чат.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/models/chat_user_model.dart';
import 'package:team3/pages/chat/view_models/chats_view_model.dart';
import 'package:team3/pages/chat/views/instants_view.dart';
import 'package:team3/pages/chat/widgets/chat_tile.dart';
import 'package:team3/pages/chat/widgets/new_chat_sheet.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/token/token_storage.dart';
import 'package:team3/pages/chat/widgets/accounts_sheet.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Рӯйхати чатҳо мисли Instagram Direct:
/// сарлавҳа (username + ✎ паёми нав) · ҷустуҷӯ · «Паёмҳо» · чатҳо.
class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  // ▶ ✎ ПАЁМИ НАВ: интихоби корбар → чат.
  Future<void> _newChat(BuildContext context, ChatsViewModel vm) async {
    final user = await showNewChatSheet(context, vm);
    if (user == null || !context.mounted) return;
    final chatId = await vm.openChatWith(user);
    if (chatId == null || !context.mounted) return;
    await Navigator.pushNamed(context, AppRoutes.chatRoom, arguments: chatId);
    await vm.refresh();
  }

  // ▶ ТАВСИЯ: пахш → чат бо ҳамон корбар.
  Future<void> _openWith(
    BuildContext context,
    ChatsViewModel vm,
    ChatUserModel user,
  ) async {
    final chatId = await vm.openChatWith(user);
    if (chatId == null || !context.mounted) return;
    await Navigator.pushNamed(context, AppRoutes.chatRoom, arguments: chatId);
    await vm.refresh();
  }

  // ▶ Рӯйхати тавсияҳо (вақте чат нест).
  Widget _suggestions(BuildContext context, ChatsViewModel vm) {
    return ListView(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.l,
            AppSizes.l,
            AppSizes.l,
            AppSizes.xs,
          ),
          child: Text('Ҳоло чат нест', style: AppTextStyles.title),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(AppSizes.l, 0, AppSizes.l, AppSizes.m),
          child: Text(
            'Ба яке аз ин одамон аввалин паёмро нависед',
            style: AppTextStyles.secondary,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.l),
          child: Text('Тавсияҳо', style: AppTextStyles.username),
        ),
        for (final u in vm.suggested)
          ListTile(
            leading: AvatarView(image: u.image, size: 48),
            title: Text(u.userName, style: AppTextStyles.username),
            subtitle: u.fullName.isEmpty
                ? null
                : Text(u.fullName, style: AppTextStyles.secondary),
            trailing: FilledButton(
              onPressed: () => _openWith(context, vm, u),
              child: const Text('Паём'),
            ),
            onTap: () => _openWith(context, vm, u),
          ),
      ],
    );
  }

  // ▶ Пурсиш пеш аз нест кардани чат.
  Future<void> _confirmDelete(
    BuildContext context,
    ChatsViewModel vm,
    ChatModel chat,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Чатро нест кунем?', style: AppTextStyles.title),
        content: Text(
          'Чат бо ${chat.userName} ва ҳамаи паёмҳо нест мешаванд.',
          style: AppTextStyles.secondary,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Бекор'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Нест кардан',
              style: AppTextStyles.body.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await vm.deleteChat(chat.chatId);
  }

  @override
  // ▶ ТАРҲИ САҲИФА.
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChatsViewModel>(
      create: ChatsViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.background,
        // ▶ INSTANTS — кунҷи рости поён.
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.s),
          child: InstantsButton(vm: vm),
        ),
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          // Номи ман + ⌄ → варақи аккаунтҳо (гузариш / илова кардан).
          title: InkWell(
            borderRadius: BorderRadius.circular(AppSizes.radius),
            onTap: () => showAccountsSheet(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    TokenStorage.userName.isEmpty
                        ? 'Паёмҳо'
                        : TokenStorage.userName,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title.copyWith(fontSize: 20),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down),
              ],
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Паёми нав',
              icon: const Icon(Icons.edit_square),
              onPressed: () => _newChat(context, vm),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.l,
                AppSizes.xs,
                AppSizes.l,
                AppSizes.s,
              ),
              child: TextField(
                onChanged: vm.setQuery,
                decoration: InputDecoration(
                  hintText: 'Ҷустуҷӯ',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.inputFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.l,
                vertical: AppSizes.s,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Паёмҳо', style: AppTextStyles.title),
              ),
            ),
            Expanded(
              child: StateView(
                viewModel: vm,
                // Чат нест, вале тавсия ҳаст → тавсияҳоро нишон медиҳем.
                isEmpty:
                    vm.chats.isEmpty &&
                    (vm.query.isNotEmpty || vm.suggested.isEmpty),
                onRetry: vm.load,
                emptyText: vm.query.isEmpty
                    ? 'Ҳоло чат нест. ✎ — паёми нав'
                    : 'Ёфт нашуд',
                child: RefreshIndicator(
                  onRefresh: vm.refresh,
                  child: vm.chats.isEmpty
                      ? _suggestions(context, vm)
                      : ListView.builder(
                          itemCount: vm.chats.length,
                          itemBuilder: (context, i) {
                            final chat = vm.chats[i];
                            return ChatTile(
                              chat: chat,
                              myId: vm.myId,
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  AppRoutes.chatRoom,
                                  arguments: chat.chatId,
                                );
                                await vm.refresh();
                              },
                              onLongPress: () =>
                                  _confirmDelete(context, vm, chat),
                            );
                          },
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
