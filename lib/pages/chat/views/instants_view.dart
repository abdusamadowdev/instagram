// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: INSTANTS — сурати лаҳзаина (мисли Instagram Instants).
// InstantsButton   — тугмаи кунҷи рости поён дар рӯйхати чатҳо.
// InstantsView     — дидани instant-ҳои омада (24 соат) + реаксия; ↖ архив.
// InstantComposeView — сурат → 2 бор пахш → матн → фиристодан.
// InstantsArchiveView — instant-ҳои ман бо реаксияҳои мардум.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/view_models/chats_view_model.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

const _emojis = ['❤️', '😂', '😮', '😢', '😍', '👍'];

/// «2 соат пеш», «5 дақ пеш».
String _ago(DateTime? d) {
  if (d == null) return '';
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'ҳозир';
  if (diff.inHours < 1) return '${diff.inMinutes} дақ пеш';
  if (diff.inDays < 1) return '${diff.inHours} соат пеш';
  return '${d.day}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}

// ▶ СУРАТ ГИРИФТАН → саҳифаи матн/фиристодан.
Future<void> captureInstant(BuildContext context, ChatsViewModel vm) async {
  final picker = ImagePicker();
  XFile? x;
  try {
    x = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
  } catch (_) {
    // Камера нест (масалан Windows) — аз галерея.
    x = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
  }
  if (x == null || !context.mounted) return;
  final bytes = await x.readAsBytes();
  if (!context.mounted) return;
  final sent = await Navigator.pushNamed(
    context,
    AppRoutes.instantCompose,
    arguments: (vm: vm, bytes: bytes, name: x.name),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Instant фиристода шуд · 24 соат')),
    );
  }
}

/// ▶ ТУГМАИ INSTANTS (кунҷи рости поён): ду корти каҷ мисли акс.
class InstantsButton extends StatelessWidget {
  const InstantsButton({super.key, required this.vm});

  final ChatsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final received = vm.receivedInstants;
    final front = received.isNotEmpty
        ? received.first.message.file
        : vm.myLiveInstant?.file;
    return GestureDetector(
      onTap: () => received.isEmpty
          ? captureInstant(context, vm)
          : Navigator.pushNamed(context, AppRoutes.instants, arguments: vm),
      onLongPress: () =>
          Navigator.pushNamed(context, AppRoutes.instants, arguments: vm),
      child: SizedBox(
        width: 72,
        height: 84,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Transform.rotate(angle: 0.18, child: _card(null)),
            Transform.rotate(angle: -0.1, child: _card(front)),
            if (received.isNotEmpty)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.like,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  child: Text(
                    '${received.length}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(String? file) => Container(
    width: 54,
    height: 68,
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.background, width: 3),
      boxShadow: [
        BoxShadow(
          color: AppColors.dark.withValues(alpha: 0.26),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: file == null
          ? const ColoredBox(
              color: AppColors.inputFill,
              child: Center(
                child: Icon(
                  Icons.photo_camera_outlined,
                  color: AppColors.textPrimary,
                ),
              ),
            )
          : NetworkImageView(image: file, placeholderIcon: null),
    ),
  );
}

/// ▶ ДИДАНИ INSTANT-ҲОИ ОМАДА. ↖ архив, поён — тугмаи акс.
class InstantsView extends StatefulWidget {
  const InstantsView({super.key, required this.vm});

  final ChatsViewModel vm;

  @override
  State<InstantsView> createState() => _InstantsViewState();
}

class _InstantsViewState extends State<InstantsView> {
  final _page = PageController();
  final _reply = TextEditingController();
  int _index = 0;
  bool _replying = false;

  @override
  void dispose() {
    _page.dispose();
    _reply.dispose();
    super.dispose();
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  bool _closing = false;

  // ▶ БОЗГАШТ БА ЧАТ (як бор).
  void _close() {
    if (_closing || !mounted) return;
    _closing = true;
    Navigator.pop(context);
  }

  // ▶ АКСИ НАВБАТӢ; агар охирин бошад → бозгашт ба чат.
  void _next(int k, int count) {
    if (k >= count - 1) {
      _close();
    } else {
      _page.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  // ▶ Ҷавоб → паём дар чат бо ҳамон шахс.
  Future<void> _sendReply(ReceivedInstant item) async {
    if (_reply.text.trim().isEmpty || _replying) return;
    setState(() => _replying = true);
    final ok = await widget.vm.replyInstant(item, _reply.text);
    if (!mounted) return;
    setState(() => _replying = false);
    if (ok) {
      _reply.clear();
      FocusScope.of(context).unfocus();
      _toast('Ҷавоб ба ${item.from.userName} фиристода шуд');
    } else {
      _toast(widget.vm.instantError ?? 'Хатогӣ');
    }
  }

  // ▶ Реаксия (ҳамон emoji боз → бекор).
  Future<void> _react(ReceivedInstant item, String emoji) async {
    final removing = item.myReaction == emoji;
    await widget.vm.reactInstant(item, emoji);
    if (!mounted) return;
    _toast(removing ? 'Реаксия бекор шуд' : '$emoji ба ${item.from.userName}');
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final list = vm.receivedInstants;
        final i = _index.clamp(0, list.isEmpty ? 0 : list.length - 1);
        return Scaffold(
          backgroundColor: AppColors.dark,
          body: SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    // ↖ АРХИВ
                    IconButton(
                      tooltip: 'Архив',
                      icon: const Icon(
                        Icons.history,
                        color: AppColors.onDark,
                        size: 28,
                      ),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.instantsArchive,
                        arguments: vm,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Instants',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.onDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.onDark),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Expanded(
                  child: list.isEmpty
                      ? const Center(
                          child: Text(
                            'Instant-и нав нест.\nАксе гиред ва ба дӯстон фиристед!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.onDark),
                          ),
                        )
                      // ▶ Пахш ба акс → навбатӣ; пас аз охирин (пахш ё
                      //   swipe) → бозгашт ба чат, мисли Instagram.
                      : NotificationListener<OverscrollNotification>(
                          onNotification: (n) {
                            if (_index == list.length - 1 && n.overscroll > 8) {
                              _close();
                            }
                            return false;
                          },
                          child: PageView.builder(
                            controller: _page,
                            itemCount: list.length,
                            onPageChanged: (v) => setState(() => _index = v),
                            itemBuilder: (context, k) => GestureDetector(
                              onTap: () => _next(k, list.length),
                              child: _InstantCard(list[k]),
                            ),
                          ),
                        ),
                ),
                if (list.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final e in _emojis)
                          GestureDetector(
                            onTap: () => _react(list[i], e),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: list[i].myReaction == e
                                    ? AppColors.onDark.withValues(alpha: 0.24)
                                    : AppColors.transparent,
                              ),
                              child: Text(
                                e,
                                style: const TextStyle(fontSize: 28),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                // ҶАВОБ + тугмаи хурди акс
                if (list.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.m,
                      0,
                      AppSizes.m,
                      AppSizes.m,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _reply,
                            style: const TextStyle(color: AppColors.onDark),
                            cursorColor: AppColors.onDark,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendReply(list[i]),
                            decoration: InputDecoration(
                              hintText: 'Ҷавоб ба ${list[i].from.userName}...',
                              hintStyle: TextStyle(
                                color: AppColors.onDark.withValues(alpha: 0.60),
                              ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.l,
                                vertical: AppSizes.m,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: AppColors.onDark.withValues(
                                    alpha: 0.38,
                                  ),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: AppColors.onDark,
                                ),
                              ),
                              suffixIcon: IconButton(
                                icon: _replying
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.onDark,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.send,
                                        color: AppColors.onDark,
                                      ),
                                onPressed: _replying
                                    ? null
                                    : () => _sendReply(list[i]),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.s),
                        IconButton(
                          tooltip: 'Акси нав',
                          icon: const Icon(
                            Icons.photo_camera_outlined,
                            color: AppColors.onDark,
                            size: 28,
                          ),
                          onPressed: () => captureInstant(context, vm),
                        ),
                      ],
                    ),
                  ),
                // ТУГМАИ КАЛОНИ АКС (вақте instant нест)
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.l),
                    child: GestureDetector(
                      onTap: () => captureInstant(context, vm),
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.onDark, width: 4),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.onDark,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InstantCard extends StatelessWidget {
  const _InstantCard(this.item);

  final ReceivedInstant item;

  @override
  Widget build(BuildContext context) {
    final m = item.message;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
      child: Column(
        children: [
          Row(
            children: [
              AvatarView(image: item.from.userImage, size: 32),
              const SizedBox(width: AppSizes.s),
              Text(
                item.from.userName,
                style: AppTextStyles.onDark.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSizes.s),
              Text(
                _ago(m.sentAt),
                style: AppTextStyles.onDark.copyWith(
                  color: AppColors.onDark.withValues(alpha: 0.60),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.m),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkImageView(image: m.file, fit: BoxFit.cover),
                  if (m.instantCaption.isNotEmpty)
                    Center(child: _CaptionPill(m.instantCaption)),
                  // Реаксияи ман дар сурат мемонад.
                  if (item.myReaction != null)
                    Positioned(
                      right: AppSizes.m,
                      bottom: AppSizes.m,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.dark.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          item.myReaction!,
                          style: const TextStyle(fontSize: 32),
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

class _CaptionPill extends StatelessWidget {
  const _CaptionPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: AppSizes.l),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSizes.m,
      vertical: AppSizes.s,
    ),
    decoration: BoxDecoration(
      color: AppColors.dark.withValues(alpha: 0.54),
      borderRadius: BorderRadius.circular(AppSizes.radius),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.onDark,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// ▶ САҲИФАИ ФИРИСТОДАН: сурат, 2 бор пахш → матн, «Фиристодан».
class InstantComposeView extends StatefulWidget {
  const InstantComposeView({
    super.key,
    required this.vm,
    required this.bytes,
    required this.name,
  });

  final ChatsViewModel vm;
  final Uint8List bytes;
  final String name;

  @override
  State<InstantComposeView> createState() => _InstantComposeViewState();
}

class _InstantComposeViewState extends State<InstantComposeView> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _editing = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() => _editing = true);
    _focus.requestFocus();
  }

  Future<void> _send() async {
    final ok = await widget.vm.sendInstant(
      ApiFile(field: 'File', fileName: widget.name, bytes: widget.bytes),
      _text.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.vm.instantError ?? 'Хатогӣ')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return Scaffold(
      backgroundColor: AppColors.dark,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 2 БОР ПАХШ → МАТН
            GestureDetector(
              onDoubleTap: _startEditing,
              onTap: () {
                if (_editing) {
                  _focus.unfocus();
                  setState(() => _editing = false);
                }
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.m,
                  56,
                  AppSizes.m,
                  96,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                  child: Image.memory(widget.bytes, fit: BoxFit.cover),
                ),
              ),
            ),
            if (_editing)
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
                  decoration: BoxDecoration(
                    color: AppColors.dark.withValues(alpha: 0.54),
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                  ),
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    textAlign: TextAlign.center,
                    maxLength: 80,
                    style: const TextStyle(
                      color: AppColors.onDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    cursorColor: AppColors.onDark,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                      hintText: 'Матн...',
                      hintStyle: TextStyle(
                        color: AppColors.onDark.withValues(alpha: 0.60),
                      ),
                    ),
                    onSubmitted: (_) => setState(() => _editing = false),
                  ),
                ),
              )
            else if (_text.text.trim().isNotEmpty)
              Center(
                child: GestureDetector(
                  onTap: _startEditing,
                  child: _CaptionPill(_text.text.trim()),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.onDark),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  Expanded(
                    child: Text(
                      'Ду бор пахш кунед — матн илова мешавад',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.onDark.withValues(alpha: 0.70),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Positioned(
              left: AppSizes.l,
              right: AppSizes.l,
              bottom: AppSizes.l,
              child: ListenableBuilder(
                listenable: vm,
                builder: (context, _) => FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: vm.sendingInstant ? null : _send,
                  icon: vm.sendingInstant
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onDark,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(
                    'Фиристодан ба ${vm.instantAudience} нафар · 24 соат',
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

/// ▶ АРХИВ: instant-ҳои ман (ҳатто пас аз 24 соат) бо реаксияҳо.
class InstantsArchiveView extends StatelessWidget {
  const InstantsArchiveView({super.key, required this.vm});

  final ChatsViewModel vm;

  void _open(BuildContext context, MyInstant it) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.l),
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageView(image: it.file),
                    if (it.caption.isNotEmpty)
                      Center(child: _CaptionPill(it.caption)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.m),
            Text(
              '${_ago(it.sentAt)} · ба ${it.sentTo} нафар фиристода шуд',
              style: AppTextStyles.secondary,
            ),
            const SizedBox(height: AppSizes.m),
            Text(
              'Реаксияҳо (${it.reactions.length})',
              style: AppTextStyles.title,
            ),
            if (it.reactions.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: AppSizes.s),
                child: Text(
                  'Ҳанӯз реаксия нест',
                  style: AppTextStyles.secondary,
                ),
              ),
            for (final r in it.reactions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: AvatarView(image: r.userImage),
                title: Text(r.userName, style: AppTextStyles.username),
                trailing: Text(r.emoji, style: const TextStyle(fontSize: 26)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final list = vm.myInstants;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            title: const Text('Архиви Instants', style: AppTextStyles.title),
          ),
          body: list.isEmpty
              ? const Center(
                  child: Text('Архив холӣ аст', style: AppTextStyles.secondary),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(2),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                    childAspectRatio: 3 / 4,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final it = list[i];
                    return GestureDetector(
                      onTap: () => _open(context, it),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          NetworkImageView(image: it.file),
                          Positioned(
                            left: 4,
                            bottom: 4,
                            child: Text(
                              _ago(it.sentAt),
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.onDark,
                                shadows: const [Shadow(blurRadius: 4)],
                              ),
                            ),
                          ),
                          if (it.reactions.isNotEmpty)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.dark.withValues(alpha: 0.54),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${it.reactions.map((r) => r.emoji).toSet().take(3).join()} ${it.reactions.length}',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.onDark,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
