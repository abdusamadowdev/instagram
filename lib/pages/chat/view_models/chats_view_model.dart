// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАНТИҚИ РӮЙХАТИ ЧАТҲО.
// chats — нав → кӯҳна бо филтри ҷустуҷӯ; load/refresh (ҳар 15 сония);
// deleteChat; searchUsers + openChatWith — барои «Паёми нав».
// unreadOf/totalUnread — нахондаҳо; 📌 pin, 🔕 mute, 🚫 block, лақаб (дар дастгоҳ).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:async';

import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/models/chat_user_model.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/pages/chat/services/chat_local_store.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Рӯйхати чатҳо: охирин паём, ҷустуҷӯ, чати нав, нест кардан.
/// Ҳар 15 сония бе loader навсозӣ мешавад.
class ChatsViewModel extends BaseViewModel {
  ChatsViewModel({ChatService? service}) : _service = service ?? ChatService();

  final ChatService _service;
  Timer? _timer;

  List<ChatModel> _chats = [];
  String query = '';

  // ----- «Паёми нав» -----
  List<ChatUserModel> users = [];
  bool searchingUsers = false;
  Timer? _debounce;

  String get myId => TokenStorage.userId;

  /// Чатҳо: аз нав ба кӯҳна (аз рӯи охирин паём), бо филтри ҷустуҷӯ.
  // ▶ РӮЙХАТ: нав → кӯҳна + филтри ҷустуҷӯ.
  List<ChatModel> get chats {
    final sorted = [..._chats]
      ..sort(
        (a, b) => (b.lastMessage?.id ?? 0).compareTo(a.lastMessage?.id ?? 0),
      );
    // Агар бо як корбар якчанд чат бошад (аз пештара), танҳо навтаринаш.
    // 📌 Часпонидашудаҳо — боло.
    sorted.sort(
      (a, b) => (isPinned(b.chatId) ? 1 : 0) - (isPinned(a.chatId) ? 1 : 0),
    );
    final seen = <String>{};
    final list = sorted.where((c) => seen.add(c.userId)).toList();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list
        .where(
          (c) =>
              c.userName.toLowerCase().contains(q) ||
              nameFor(c).toLowerCase().contains(q),
        )
        .toList();
  }

  /// Тавсияҳо — вақте чат нест, корбаронеро нишон медиҳем, ки ба онҳо
  /// навиштан мумкин аст.
  List<ChatUserModel> suggested = [];

  // ▶ БОРИ АВВАЛ: чатҳо + таймери 15 сония.
  Future<void> load() async {
    await run(_fetch);
    _timer ??= Timer.periodic(const Duration(seconds: 15), (_) => refresh());
    if (_chats.isEmpty) unawaited(loadSuggested());
  }

  // ▶ ТАВСИЯҲО: корбарон (бе худам), то 15 нафар.
  Future<void> loadSuggested() async {
    try {
      final list = await _service.searchUsers('');
      // Худам ва касоне, ки бо онҳо чат ҳаст — тавсия намешаванд.
      suggested = list
          .where((u) => u.id != myId && _chatWith(u.id) == null)
          .take(15)
          .toList();
      update();
    } on ApiException {
      // Тавсия нашуд — танҳо матни холӣ мемонад.
    }
  }

  /// Навсозии ором (бе loader ва бе нишон додани хато).
  // ▶ НАВСОЗИИ ОРОМ (бе loader).
  Future<void> refresh() async {
    try {
      await _fetch();
      update();
    } on ApiException {
      // Дафъаи дигар боз кӯшиш мекунем.
    }
  }

  // ▶ Чатҳо + охирин паёми ҳар чат.
  Future<void> _fetch() async {
    await _store.ensureLoaded();
    final list = await _service.getChats();
    // get-chats охирин паёмро намедиҳад — барои ҳар чат алоҳида мегирем.
    await Future.wait(
      list.map((c) async {
        try {
          final messages = await _service.getMessages(c.chatId);
          // Охирин паёми воқеӣ (бе маркерҳои «менависад»/«дида шуд»).
          // Реаксия ҳамчун паём ҳисоб намешавад — танҳо зери худи паём.
          final real = messages.where((m) => !m.isSignal && !m.isReaction);
          c.lastMessage = real.isEmpty ? null : real.last;
          _messages[c.chatId] = messages;
        } on ApiException {
          c.lastMessage = null;
        }
      }),
    );
    _chats = list;
  }

  // =================== INSTANTS ===================
  /// Ҳамаи паёмҳои ҳар чат (барои instant-ҳо ва реаксияҳояшон).
  final Map<int, List<MessageModel>> _messages = {};

  bool sendingInstant = false;

  /// Хатои instant (дар SnackBar нишон дода мешавад).
  String? instantError;

  /// Реаксияҳо ба паём дар як чат: userId → (emoji, id-и паёми реаксия).
  Map<String, (String, int)> _reactionsOn(int chatId, int messageId) {
    final out = <String, (String, int)>{};
    for (final m in _messages[chatId] ?? const <MessageModel>[]) {
      if (m.reactionTarget == messageId && m.reactionEmoji.isNotEmpty) {
        out[m.userId] = (m.reactionEmoji, m.id);
      }
    }
    return out;
  }

  ChatModel? _chatById(int chatId) {
    for (final c in _chats) {
      if (c.chatId == chatId) return c;
    }
    return null;
  }

  /// Instant-ҳое, ки ба ман омадаанд ва 24 соат нагузаштааст (нав → кӯҳна).
  // ▶ INSTANT-ҲОИ ОМАДА (зинда).
  List<ReceivedInstant> get receivedInstants {
    final out = <ReceivedInstant>[];
    for (final e in _messages.entries) {
      final chat = _chatById(e.key);
      if (chat == null) continue;
      for (final m in e.value) {
        if (m.isInstant && m.userId != myId && m.hasFile && m.instantAlive) {
          out.add(
            ReceivedInstant(
              chatId: e.key,
              message: m,
              from: chat,
              myReaction: _reactionsOn(e.key, m.id)[myId]?.$1,
            ),
          );
        }
      }
    }
    out.sort((a, b) => b.message.id.compareTo(a.message.id));
    return out;
  }

  /// Архиви instant-ҳои ман (ҳамааш, ҳатто кӯҳна) бо реаксияҳои мардум.
  // ▶ АРХИВ: instant-ҳои ман + реаксияҳо.
  List<MyInstant> get myInstants {
    final groups = <String, MyInstant>{};
    for (final e in _messages.entries) {
      for (final m in e.value) {
        if (!m.isInstant || m.userId != myId) continue;
        final g = groups.putIfAbsent(
          m.instantGroup,
          () => MyInstant(
            file: m.file,
            caption: m.instantCaption,
            sentAt: m.sentAt,
          ),
        );
        g.sentTo++;
        final partner = _chatById(e.key);
        for (final r in _reactionsOn(e.key, m.id).entries) {
          if (r.key == myId) continue;
          g.reactions.add((
            userName: partner?.userName ?? '',
            userImage: partner?.userImage ?? '',
            emoji: r.value.$1,
          ));
        }
      }
    }
    final list = groups.values.toList()
      ..sort(
        (a, b) => (b.sentAt ?? DateTime(0)).compareTo(a.sentAt ?? DateTime(0)),
      );
    return list;
  }

  /// Instant-и охирини ман, агар ҳанӯз зинда бошад (барои тугма).
  MyInstant? get myLiveInstant {
    final list = myInstants;
    if (list.isEmpty) return null;
    final s = list.first.sentAt;
    if (s != null && DateTime.now().difference(s) >= MessageModel.instantLife) {
      return null;
    }
    return list.first;
  }

  /// Ба чанд нафар instant меравад.
  int get instantAudience => chats.length;

  /// Instant-ро ба ҳамаи ҳамсуҳбатон мефиристад.
  // ▶ ФИРИСТОДАНИ INSTANT.
  Future<bool> sendInstant(ApiFile file, String caption) async {
    final targets = chats;
    if (targets.isEmpty) {
      instantError =
          'Аввал бо касе чат кушоед — instant ба ҳамсуҳбатон меравад.';
      update();
      return false;
    }
    sendingInstant = true;
    instantError = null;
    update();
    final group = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    try {
      await Future.wait(
        targets.map(
          (c) => _service.sendMessage(
            c.chatId,
            text: MessageModel.encodeInstant(group, caption),
            file: file,
          ),
        ),
      );
      await _fetch();
      return true;
    } on ApiException catch (e) {
      instantError = e.message;
      return false;
    } finally {
      sendingInstant = false;
      update();
    }
  }

  /// Ҷавоб ба instant — паёми оддӣ дар чат бо ҳамон шахс.
  // ▶ ҶАВОБ БА INSTANT.
  Future<bool> replyInstant(ReceivedInstant i, String text) async {
    final t = text.trim();
    if (t.isEmpty) return false;
    try {
      await _service.sendMessage(i.chatId, text: '↪️ 📸 Instant: $t');
      _messages[i.chatId] = await _service.getMessages(i.chatId);
      update();
      return true;
    } on ApiException catch (e) {
      instantError = e.message;
      update();
      return false;
    }
  }

  /// Реаксия ба instant: ҳамон emoji → бекор, дигар → иваз.
  // ▶ РЕАКСИЯ БА INSTANT.
  Future<void> reactInstant(ReceivedInstant i, String emoji) async {
    try {
      final mine = _reactionsOn(i.chatId, i.message.id)[myId];
      if (mine != null) await _service.deleteMessage(mine.$2);
      if (mine?.$1 != emoji) {
        await _service.sendMessage(
          i.chatId,
          text: MessageModel.encodeReaction(i.message.id, emoji),
        );
      }
      _messages[i.chatId] = await _service.getMessages(i.chatId);
      update();
    } on ApiException catch (e) {
      instantError = e.message;
      update();
    }
  }

  // ▶ Ҷустуҷӯ дар рӯйхат.
  void setQuery(String value) {
    query = value;
    update();
  }

  // ▶ НЕСТ КАРДАНИ ЧАТ.
  Future<void> deleteChat(int chatId) async {
    if (await run(() => _service.deleteChat(chatId))) {
      _chats.removeWhere((c) => c.chatId == chatId);
      update();
    }
  }

  /// Ҷустуҷӯи корбар (бо таъхири 400 мс, то ҳар ҳарф дархост нафиристад).
  // ▶ ҶУСТУҶӮИ КОРБАР барои «Паёми нав».
  void searchUsers(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      searchingUsers = true;
      update();
      try {
        users = await _service.searchUsers(text.trim());
      } on ApiException {
        users = [];
      }
      searchingUsers = false;
      update();
    });
  }

  /// Чат бо корбар месозад (ё мавҷударо медиҳад) ва chatId бармегардонад.
  // ▶ ЧАТ БО КОРБАР: месозад ё мавҷударо медиҳад.
  /// Ба як корбар ду чат сохта намешавад: аввал чатҳои мавҷуда санҷида
  /// мешаванд; пахши дубора то анҷоми дархост нодида гирифта мешавад.
  Future<int?> openChatWith(ChatUserModel user) async {
    if (_opening) return null;
    _opening = true;
    try {
      final existing = _chatWith(user.id);
      if (existing != null) return existing;

      var chatId = 0;
      final ok = await run(() async {
        // Рӯйхат метавонад кӯҳна бошад — аз сервер аз нав месанҷем.
        await _fetch();
        chatId = _chatWith(user.id) ?? await _service.createChat(user.id);
      });
      if (!ok || chatId == 0) return null;
      unawaited(refresh());
      return chatId;
    } finally {
      _opening = false;
    }
  }

  bool _opening = false;

  int? _chatWith(String userId) {
    for (final c in _chats) {
      if (c.userId == userId) return c.chatId;
    }
    return null;
  }

  // =================== НАХОНДАҲО, PIN, MUTE, BLOCK, ЛАҚАБ ===================
  final ChatLocalStore _store = ChatLocalStore.instance;

  // ▶ ШУМОРАИ ПАЁМҲОИ НАХОНДА дар як чат.
  //   «Дида шуд» = калонтарини: дар ҳамин дастгоҳ (lastSeen), маркери «👁seen»-и
  //   ман (аз ҳар дастгоҳ) ва охирин паёми худам.
  int unreadOf(int chatId) {
    if (isBlocked(chatId)) return 0;
    final list = _messages[chatId] ?? const <MessageModel>[];
    var seen = _store.lastSeen[chatId] ?? 0;
    for (final m in list) {
      if (m.userId != myId) continue;
      final id = m.isSeen ? (m.seenTarget ?? 0) : m.id;
      if (id > seen) seen = id;
    }
    return list
        .where(
          (m) =>
              m.userId != myId &&
              m.id > seen &&
              !m.isSignal &&
              !m.isReaction &&
              !m.isInstant,
        )
        .length;
  }

  // ▶ Ҳамаи нахондаҳо (бе чатҳои хомӯш) — барои badge.
  int get totalUnread => [
    for (final c in chats)
      if (!isMuted(c.chatId)) unreadOf(c.chatId),
  ].fold(0, (a, b) => a + b);

  bool isPinned(int chatId) => _store.pinned.contains(chatId);
  bool isMuted(int chatId) => _store.muted.contains(chatId);
  bool isBlocked(int chatId) => _store.blocked.contains(chatId);

  // ▶ Ном барои нишон додан: лақаб (агар бошад) ё username.
  String nameFor(ChatModel c) => _store.nicknames[c.chatId] ?? c.userName;

  String? nicknameOf(int chatId) => _store.nicknames[chatId];

  // ▶ 📌 / 🔕 / 🚫 — гузоштан ё гирифтан.
  Future<void> togglePin(int chatId) async {
    await _store.togglePin(chatId);
    update();
  }

  Future<void> toggleMute(int chatId) async {
    await _store.toggleMute(chatId);
    update();
  }

  Future<void> toggleBlock(int chatId) async {
    await _store.toggleBlock(chatId);
    update();
  }

  // ▶ ЛАҚАБ (холӣ → нест).
  Future<void> setNickname(int chatId, String name) async {
    await _store.setNickname(chatId, name);
    update();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _debounce?.cancel();
    super.dispose();
  }
}

/// Instant, ки ба ман омад.
class ReceivedInstant {
  ReceivedInstant({
    required this.chatId,
    required this.message,
    required this.from,
    this.myReaction,
  });

  final int chatId;
  final MessageModel message;
  final ChatModel from;
  final String? myReaction;
}

/// Instant-и ман дар архив (як instant — ба ҳамаи ҳамсуҳбатон).
class MyInstant {
  MyInstant({required this.file, required this.caption, required this.sentAt});

  final String file;
  final String caption;
  final DateTime? sentAt;
  int sentTo = 0;
  final List<({String userName, String userImage, String emoji})> reactions =
      [];
}
