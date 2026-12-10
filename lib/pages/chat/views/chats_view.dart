// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ РӮЙХАТИ ЧАТҲО (Direct).
// Мисли Instagram: номи ман ⌄ + ✎ · Search · қатори «Your note» ва дӯстон ·
// «Messages · Requests» · рӯйхат.
// Пахш → чат; пахши дароз → меню: 📌 pin, 🔕 mute, лақаб, 🚫 блок, нест кардан.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/models/chat_user_model.dart';
import 'package:team3/pages/chat/view_models/chats_view_model.dart';
import 'package:team3/pages/chat/views/instants_view.dart';
import 'package:team3/pages/chat/widgets/chat_actions_sheet.dart';
import 'package:team3/pages/chat/widgets/chat_tile.dart';
import 'package:team3/pages/chat/widgets/new_chat_sheet.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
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
  const ChatsView({super.key, this.createViewModel});

  /// Барои тестҳо/скриншотҳо.
  final ChatsViewModel Function()? createViewModel;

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

  // ▶ Ба чат гузаштан ва баъд навсозӣ.
  Future<void> _open(
    BuildContext context,
    ChatsViewModel vm,
    int chatId,
  ) async {
    await Navigator.pushNamed(context, AppRoutes.chatRoom, arguments: chatId);
    await vm.refresh();
  }

  @override
  // ▶ ТАРҲИ САҲИФА.
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChatsViewModel>(
      create: createViewModel ?? ChatsViewModel.new,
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
          centerTitle: true,
          automaticallyImplyLeading: false,
          // Номи ман + ⌄ → варақи аккаунтҳо (гузариш / илова кардан).
          title: GestureDetector(
            onTap: () => showAccountsSheet(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    TokenStorage.userName.isEmpty
                        ? 'Messages'
                        : TokenStorage.userName,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title.copyWith(fontSize: 21),
                  ),
                ),
                const SizedBox(width: AppSizes.xs),
                const Icon(AppIcons.chevronDown, size: 16),
              ],
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'New message',
              icon: const Icon(AppIcons.newMessage, size: 28),
              onPressed: () => _newChat(context, vm),
            ),
            const SizedBox(width: AppSizes.xs),
          ],
        ),
        body: Column(
          children: [
            _SearchPill(onChanged: vm.setQuery),
            Expanded(
              child: StateView(
                viewModel: vm,
                // Чат нест, вале тавсия ҳаст → тавсияҳоро нишон медиҳем.
                isEmpty:
                    vm.chats.isEmpty &&
                    (vm.query.isNotEmpty || vm.suggested.isEmpty),
                onRetry: vm.load,
                emptyText: vm.query.isEmpty
                    ? 'No messages yet. Tap ✎ to start a chat'
                    : 'No results',
                child: RefreshIndicator(
                  color: AppColors.textPrimary,
                  onRefresh: vm.refresh,
                  child: vm.chats.isEmpty
                      ? _suggestions(context, vm)
                      : ListView(
                          padding: const EdgeInsets.only(bottom: 96),
                          children: [
                            if (vm.query.isEmpty)
                              _NotesRow(
                                vm: vm,
                                onOpen: (id) => _open(context, vm, id),
                              ),
                            const _MessagesHeader(),
                            for (final chat in vm.chats)
                              ChatTile(
                                chat: chat,
                                myId: vm.myId,
                                name: vm.nameFor(chat),
                                unread: vm.unreadOf(chat.chatId),
                                pinned: vm.isPinned(chat.chatId),
                                muted: vm.isMuted(chat.chatId),
                                blocked: vm.isBlocked(chat.chatId),
                                onTap: () => _open(context, vm, chat.chatId),
                                onLongPress: () =>
                                    showChatActions(context, vm, chat),
                              ),
                          ],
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

/// Майдони ҷустуҷӯ — «капсула» мисли Instagram.
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.l,
        AppSizes.xs,
        AppSizes.l,
        AppSizes.s,
      ),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            const Icon(
              AppIcons.search,
              size: 20,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSizes.s),
            Expanded(
              child: TextField(
                onChanged: onChanged,
                style: AppTextStyles.body,
                decoration: const InputDecoration(
                  hintText: 'Search',
                  hintStyle: AppTextStyles.secondary,
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Қатори боло: «Your note» ва дӯстоне, ки бо онҳо чат ҳаст.
class _NotesRow extends StatelessWidget {
  const _NotesRow({required this.vm, required this.onOpen});

  final ChatsViewModel vm;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final friends = vm.chats.take(12).toList();
    return SizedBox(
      height: 132,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s),
        children: [
          const _NoteAvatar(
            image: null,
            label: 'Your note',
            bubble: 'Note...',
            secondary: true,
          ),
          for (final c in friends)
            GestureDetector(
              onTap: () => onOpen(c.chatId),
              child: _NoteAvatar(image: c.userImage, label: vm.nameFor(c)),
            ),
        ],
      ),
    );
  }
}

class _NoteAvatar extends StatelessWidget {
  const _NoteAvatar({
    required this.image,
    required this.label,
    this.bubble,
    this.secondary = false,
  });

  final String? image;
  final String label;
  final String? bubble;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      child: Column(
        children: [
          const SizedBox(height: AppSizes.l),
          Stack(
            clipBehavior: Clip.none,
            children: [
              AvatarView(image: image, size: 76),
              if (bubble != null)
                Positioned(
                  top: -14,
                  left: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.s,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(bubble!, style: AppTextStyles.small),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: secondary ? AppTextStyles.small : AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

/// «Messages» ······ «Requests».
class _MessagesHeader extends StatelessWidget {
  const _MessagesHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.l,
        AppSizes.s,
        AppSizes.l,
        AppSizes.xs,
      ),
      child: Row(
        children: [
          const Text('Messages', style: AppTextStyles.title),
          const Spacer(),
          Text(
            'Requests',
            style: AppTextStyles.title.copyWith(color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}
