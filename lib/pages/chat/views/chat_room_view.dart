// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САҲИФАИ ЯК ЧАТ.
// Боло: аватар + ном (→ профил). Мобайн: паёмҳо (нав — поён), сана байни онҳо.
// Поён: 📷 камера · «Паём...» · 🎤 овоз · 🖼 сурат ё «Фиристодан».
// 🎤 — сатри сабт (VoiceRecorderBar): 🗑 бекор ё ➤ фиристодан.
// Пахши дароз ба паём → реаксия / ҷавоб / фиристодан ба… / нусха / бекор кардан.
// «•••» вақте ӯ менависад; «Дида шуд» зери охирин паёми ман; сатри «Ҷавоб ба …».
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/pages/chat/view_models/chat_room_view_model.dart';
import 'package:team3/pages/chat/widgets/forward_sheet.dart';
import 'package:team3/pages/chat/widgets/message_actions_sheet.dart';
import 'package:team3/pages/chat/widgets/message_bubble.dart';
import 'package:team3/pages/chat/widgets/voice_recorder_bar.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/count_format.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Як чат. Аргумент: `chatId` (int).
/// Паёмҳо (нав — поён), сурат, реаксия, нусха, бекор кардан.
class ChatRoomView extends StatefulWidget {
  const ChatRoomView({super.key, required this.chatId, this.createViewModel});

  final int chatId;

  /// Барои тестҳо/скриншотҳо.
  final ChatRoomViewModel Function()? createViewModel;

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView> {
  final _text = TextEditingController();
  final _picker = ImagePicker();
  bool _hasText = false;

  /// Овоз сабт мешавад — ба ҷои майдони навиштан сатри сабт.
  bool _recording = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      final has = _text.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // ▶ Фиристодани матн (агар нашуд — матн бармегардад).
  Future<void> _sendText(ChatRoomViewModel vm) async {
    final t = _text.text;
    _text.clear();
    if (!await vm.sendText(t)) _text.text = t;
  }

  // ▶ Интихоби сурат (камера/галерея) ва фиристодан.
  Future<void> _pickImage(ChatRoomViewModel vm, ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 85);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    await vm.sendImage(ApiFile(field: 'File', fileName: x.name, bytes: bytes));
  }

  // ▶ ПАХШИ ДАРОЗ: реаксия / нусха / бекор кардан.
  Future<void> _onLongPress(ChatRoomViewModel vm, MessageModel m) async {
    final mine = vm.isMine(m);
    final action = await showMessageActions(
      context,
      mine: mine,
      hasText: m.body.isNotEmpty,
      myReaction: vm.reactionsOn(m.id)[vm.myId]?.$1,
    );
    if (!mounted || action == null) return;
    switch (action) {
      case ReactAction(:final emoji):
        await vm.react(m, emoji);
      case ReplyAction():
        vm.setReply(m);
      case ForwardAction():
        final ids = await showForwardSheet(context, vm.chatsForForward());
        if (ids == null || ids.isEmpty || !mounted) return;
        final ok = await vm.forward(m, ids);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ok ? 'Ба ${ids.length} чат фиристода шуд' : 'Фиристода нашуд',
              ),
            ),
          );
        }
      case CopyAction():
        await Clipboard.setData(ClipboardData(text: m.body));
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Нусха гирифта шуд')));
        }
      case UnsendAction():
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(
              'Фиристоданро бекор кунем?',
              style: AppTextStyles.title,
            ),
            content: const Text(
              'Паём барои ҳама нест мешавад.',
              style: AppTextStyles.secondary,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Не'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'Бекор кардан',
                  style: AppTextStyles.body.copyWith(color: AppColors.error),
                ),
              ),
            ],
          ),
        );
        if (ok == true) await vm.unsend(m);
    }
  }

  // ▶ Суратро калон нишон медиҳад.
  void _openImage(MessageModel m) {
    showDialog<void>(
      context: context,
      barrierColor: AppColors.overlay,
      builder: (context) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: InteractiveViewer(
          child: Center(
            child: NetworkImageView(image: m.file, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }

  @override
  // ▶ ТАРҲИ САҲИФА: сарлавҳа, паёмҳо, майдони навиштан.
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChatRoomViewModel>(
      create:
          widget.createViewModel ?? () => ChatRoomViewModel(widget.chatId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final list = vm.messages;
        // Охирин паёми ман — зери он «Дида шуд».
        var lastMineId = -1;
        for (final m in list) {
          if (vm.isMine(m)) lastMineId = m.id;
        }
        final partner = vm.partner;
        return Scaffold(
          backgroundColor: AppColors.background,
          // ▶ САРЛАВҲА мисли Instagram: ← · аватар · ном/username · 📞 · 🎥
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            titleSpacing: 0,
            leading: IconButton(
              icon: const Icon(AppIcons.back, size: 28),
              onPressed: () => Navigator.maybePop(context),
            ),
            title: InkWell(
              onTap: () => _openProfile(vm),
              child: Row(
                children: [
                  AvatarView(image: partner?.userImage, size: 36),
                  const SizedBox(width: AppSizes.m),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _displayName(vm),
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.username.copyWith(fontSize: 16),
                        ),
                        if (partner != null)
                          Text(
                            partner.userName,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.secondary.copyWith(
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Audio call',
                icon: const Icon(AppIcons.phone, size: 26),
                onPressed: () => _call(context),
              ),
              IconButton(
                tooltip: 'Video call',
                icon: const Icon(AppIcons.video, size: 28),
                onPressed: () => _call(context),
              ),
              const SizedBox(width: AppSizes.xs),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: StateView(
                  viewModel: vm,
                  // Чат холӣ бошад ҳам — корти профил нишон дода мешавад.
                  isEmpty: list.isEmpty && partner == null,
                  onRetry: vm.load,
                  emptyText: 'Say hi 👋',
                  // reverse: нав дар поён, ва рӯйхат худкор поён меравад.
                  child: ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.m,
                      vertical: AppSizes.s,
                    ),
                    // +1 — корти профил дар болотарин ҷо (охири рӯйхати reverse).
                    itemCount: list.length + (vm.theyTyping ? 1 : 0) + 1,
                    itemBuilder: (context, index) {
                      if (index == list.length + (vm.theyTyping ? 1 : 0)) {
                        return _ProfileCard(
                          vm: vm,
                          name: _displayName(vm),
                          onView: () => _openProfile(vm),
                        );
                      }
                      // ▶ «•••» — ҳамсуҳбат менависад (дар поёнтарин ҷо).
                      if (vm.theyTyping) {
                        if (index == 0) {
                          return TypingBubble(image: partner?.userImage);
                        }
                        index--;
                      }
                      final i = list.length - 1 - index;
                      final m = list[i];
                      final prev = i > 0 ? list[i - 1] : null;
                      final next = i < list.length - 1 ? list[i + 1] : null;
                      final mine = vm.isMine(m);
                      final showTime =
                          m.sentAt != null &&
                          (prev?.sentAt == null ||
                              m.sentAt!.difference(prev!.sentAt!).inMinutes >
                                  15);
                      return Column(
                        children: [
                          if (showTime) TimeDivider(m.sentAt!),
                          MessageBubble(
                            message: m,
                            mine: mine,
                            showAvatar: !mine && next?.userId != m.userId,
                            reactions: [
                              for (final r in vm.reactionsOn(m.id).values) r.$1,
                            ],
                            onLongPress: () => _onLongPress(vm, m),
                            onImageTap: () => _openImage(m),
                            chatId: vm.chatId,
                          ),
                          // ▶ «Дида шуд» зери охирин паёми ман.
                          if (mine && m.id == lastMineId && vm.seenUpTo >= m.id)
                            const Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: EdgeInsets.only(right: 4, top: 2),
                                child: Text(
                                  'Seen',
                                  style: AppTextStyles.caption,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (vm.sendError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
                  child: Text(
                    vm.sendError!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              if (vm.sending) const LinearProgressIndicator(minHeight: 2),
              if (vm.replyingTo != null) _replyBar(vm),
              if (_recording)
                VoiceRecorderBar(
                  onCancel: () => setState(() => _recording = false),
                  onError: (message) =>
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(message))),
                  onSend: (file, seconds) {
                    setState(() => _recording = false);
                    vm.sendVoice(file, seconds);
                  },
                )
              else
                _composer(vm),
            ],
          ),
        );
      },
    );
  }

  // ▶ Сатри «Ҷавоб ба …» болои майдони навиштан (✕ — бекор).
  Widget _replyBar(ChatRoomViewModel vm) {
    final to = vm.replyingTo!;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSizes.s, AppSizes.s, AppSizes.s, 0),
      padding: const EdgeInsets.only(left: AppSizes.m),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Row(
        children: [
          const Icon(Icons.reply, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSizes.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.isMine(to)
                      ? 'Replying to yourself'
                      : 'Replying to ${to.userName}',
                  style: AppTextStyles.username,
                ),
                Text(
                  to.preview(mine: false),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.secondary,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Cancel',
            icon: const Icon(AppIcons.close, size: 18),
            onPressed: () => vm.setReply(null),
          ),
        ],
      ),
    );
  }

  // ▶ Майдони навиштан мисли Instagram: 📷 | «Message...» | 🎤 🖼 😊 ⊕ ё «Send».
  Widget _composer(ChatRoomViewModel vm) {
    Widget tool(IconData icon, String tip, VoidCallback onTap) => IconButton(
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 26, color: AppColors.textPrimary),
      onPressed: vm.sending ? null : onTap,
    );
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          AppSizes.s,
          AppSizes.xs,
          AppSizes.s,
          AppSizes.s,
        ),
        padding: const EdgeInsets.all(AppSizes.xs),
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            InkWell(
              customBorder: const CircleBorder(),
              onTap: vm.sending
                  ? null
                  : () => _pickImage(vm, ImageSource.camera),
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  AppIcons.camera,
                  size: 24,
                  color: AppColors.onDark,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.s),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onChanged: vm.onTyping,
                  onSubmitted: (_) => _sendText(vm),
                  style: AppTextStyles.body.copyWith(fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'Message...',
                    hintStyle: AppTextStyles.secondary.copyWith(fontSize: 16),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            if (_hasText)
              Padding(
                padding: const EdgeInsets.only(left: AppSizes.xs),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: vm.sending ? null : () => _sendText(vm),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      AppIcons.share,
                      size: 22,
                      color: AppColors.onDark,
                    ),
                  ),
                ),
              )
            else ...[
              tool(
                AppIcons.mic,
                'Voice message',
                () => setState(() => _recording = true),
              ),
              tool(
                AppIcons.image,
                'Gallery',
                () => _pickImage(vm, ImageSource.gallery),
              ),
              tool(AppIcons.smile, 'Sticker', () => _sendQuick(vm, '😊')),
              tool(AppIcons.plusCircle, 'More', () => _sendQuick(vm, '❤️')),
            ],
          ],
        ),
      ),
    );
  }

  /// Номи ҳамсуҳбат: ном (агар бошад), вагарна username.
  String _displayName(ChatRoomViewModel vm) {
    final name = vm.partnerInfo?.fullName ?? '';
    if (name.trim().isNotEmpty) return name;
    return vm.partner?.userName ?? 'Chat';
  }

  void _openProfile(ChatRoomViewModel vm) {
    final p = vm.partner;
    if (p == null) return;
    Navigator.pushNamed(context, AppRoutes.profile, arguments: p.userId);
  }

  /// Як emoji-ро фавран мефиристад (😊 / ❤️), мисли Instagram.
  void _sendQuick(ChatRoomViewModel vm, String emoji) {
    _text.text = emoji;
    _sendText(vm);
  }

  /// Сервер ҳоло занг надорад — мегӯем, на ин ки тугма «кор накунад».
  void _call(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Calls are not available yet')),
    );
  }
}

/// Корти болои чат мисли Instagram: аватари калон, ном, username,
/// «191 followers · 0 posts» ва тугмаи «View profile».
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.vm,
    required this.name,
    required this.onView,
  });

  final ChatRoomViewModel vm;
  final String name;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final p = vm.partner;
    if (p == null) return const SizedBox(height: AppSizes.l);
    final info = vm.partnerInfo;
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.l, bottom: AppSizes.xxl),
      child: Column(
        children: [
          AvatarView(image: p.userImage, size: 96),
          const SizedBox(height: AppSizes.m),
          Text(
            name,
            style: AppTextStyles.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            p.userName,
            style: AppTextStyles.secondary.copyWith(fontSize: 15),
          ),
          if (info != null) ...[
            const SizedBox(height: 2),
            Text(
              '${formatCount(info.followers)} followers · '
              '${formatCount(info.posts)} posts',
              style: AppTextStyles.secondary.copyWith(fontSize: 15),
            ),
          ],
          const SizedBox(height: AppSizes.m),
          Material(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppSizes.radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSizes.radius),
              onTap: onView,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.l,
                  vertical: AppSizes.s,
                ),
                child: Text(
                  'View profile',
                  style: AppTextStyles.username.copyWith(fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
