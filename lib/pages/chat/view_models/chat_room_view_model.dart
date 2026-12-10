// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАНТИҚИ ЯК ЧАТ.
// messages (бе реаксияҳо), partner — ҳамсуҳбат; refresh ҳар 5 сония;
// sendText, sendImage, react (гузоштан/иваз/бекор), unsend (бекор кардани паём).
// «менависад…» (onTyping/stopTyping/theyTyping), «Дида шуд» (seenUpTo, _sendSeen),
// ҷавоб (replyingTo/setReply), forward ба чанд чат (forward, chatsForForward).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:async';

import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/pages/chat/services/chat_local_store.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Як чат: паёмҳо, фиристодани матн/сурат, реаксия, бекор кардани паём.
/// Ҳар 5 сония паёмҳои нав бе loader гирифта мешаванд.
class ChatRoomViewModel extends BaseViewModel {
  ChatRoomViewModel(this.chatId, {ChatService? service})
    : _service = service ?? ChatService();

  final int chatId;
  final ChatService _service;
  Timer? _timer;

  /// Ҳамсуҳбат (аз `get-chats`, чунки route танҳо chatId медиҳад).
  ChatModel? partner;

  /// Корти болои чат: ном, followers, posts (агар сервер дод).
  ({String fullName, int followers, int posts})? partnerInfo;

  /// Ҳамаи паёмҳо аз сервер (бо реаксияҳо).
  List<MessageModel> _all = [];

  /// Паём ҳоло фиристода мешавад.
  bool sending = false;

  /// Хатои фиристодан (loader-и пурраро нишон намедиҳем).
  String? sendError;

  String get myId => TokenStorage.userId;

  bool isMine(MessageModel m) => m.userId == myId;

  /// Паёмҳое, ки ҳамчун ҳубоб нишон дода мешаванд (кӯҳна → нав).
  // ▶ ПАЁМҲОИ НАМОЁН (бе реаксияҳо).
  // Instant-ҳо дар чат нестанд — онҳо дар тугмаи Instants (рӯйхати чатҳо).
  List<MessageModel> get messages =>
      _all.where((m) => !m.isReaction && !m.isInstant && !m.isSignal).toList();

  /// Реаксияҳо ба паём: userId → (emoji, id-и паёми реаксия).
  // ▶ РЕАКСИЯҲО ба як паём.
  Map<String, (String, int)> reactionsOn(int messageId) {
    final out = <String, (String, int)>{};
    for (final m in _all) {
      if (m.reactionTarget == messageId && m.reactionEmoji.isNotEmpty) {
        out[m.userId] = (m.reactionEmoji, m.id);
      }
    }
    return out;
  }

  // ▶ БОРИ АВВАЛ: паёмҳо + ҳамсуҳбат + таймери 5 сония.
  Future<void> load() async {
    await run(() async {
      _all = await _service.getMessages(chatId);
      await _loadPartner();
    });
    _computeSignals();
    unawaited(_sendSeen());
    // Ҳар 2 сония — паёмҳои нав қариб фавран меоянд.
    _timer ??= Timer.periodic(const Duration(seconds: 2), (_) => refresh());
  }

  // ▶ Ҳамсуҳбатро аз get-chats меёбад.
  Future<void> _loadPartner() async {
    if (partner != null) return;
    try {
      final chats = await _service.getChats();
      for (final c in chats) {
        if (c.chatId == chatId) partner = c;
      }
      final p = partner;
      if (p != null && p.userId.isNotEmpty) {
        partnerInfo = await _service.getProfileSummary(p.userId);
      }
    } on ApiException {
      // Сарлавҳа бе ном мемонад — паёмҳо муҳимтаранд.
    }
  }

  /// Навсозии ором.
  // ▶ НАВСОЗИИ ОРОМ (паёмҳои нав).
  Future<void> refresh() async {
    try {
      final list = await _service.getMessages(chatId);
      final changed =
          list.length != _all.length ||
          (list.isNotEmpty && list.last.id != _all.last.id);
      _all = list;
      final wasTyping = theyTyping;
      final wasSeen = seenUpTo;
      _computeSignals();
      unawaited(_sendSeen());
      if (changed || wasTyping != theyTyping || wasSeen != seenUpTo) update();
    } on ApiException {
      // Дафъаи дигар.
    }
  }

  // ▶ Ҳар амали фиристодан: loader-и хурд + хато.
  Future<bool> _send(Future<void> Function() action) async {
    sending = true;
    sendError = null;
    update();
    try {
      await action();
      await refresh();
      return true;
    } on ApiException catch (e) {
      sendError = e.message;
      return false;
    } finally {
      sending = false;
      update();
    }
  }

  // ▶ ФИРИСТОДАНИ МАТН.
  Future<bool> sendText(String text) {
    final t = text.trim();
    if (t.isEmpty) return Future.value(false);
    final to = replyingTo;
    final body = to == null ? t : MessageModel.encodeReply(to, t);
    replyingTo = null;
    unawaited(stopTyping());
    return _send(() => _service.sendMessage(chatId, text: body));
  }

  // ▶ ФИРИСТОДАНИ ОВОЗ: файли аудио + нишони «🎤voice:<сонияҳо>».
  Future<bool> sendVoice(ApiFile file, int seconds) => _send(
    () => _service.sendMessage(
      chatId,
      text: MessageModel.encodeVoice(seconds),
      file: file,
    ),
  );

  // ▶ ФИРИСТОДАНИ СУРАТ.
  Future<bool> sendImage(ApiFile file, {String? caption}) => _send(
    () => _service.sendMessage(
      chatId,
      text: (caption ?? '').trim().isEmpty ? null : caption!.trim(),
      file: file,
    ),
  );

  /// Реаксия: ҳамон emoji → бекор; дигар → иваз (кӯҳна нест мешавад).
  // ▶ РЕАКСИЯ: ҳамон emoji → бекор, дигар → иваз.
  Future<void> react(MessageModel m, String emoji) => _send(() async {
    final mine = reactionsOn(m.id)[myId];
    if (mine != null) await _service.deleteMessage(mine.$2);
    if (mine?.$1 != emoji) {
      await _service.sendMessage(
        chatId,
        text: MessageModel.encodeReaction(m.id, emoji),
      );
    }
  });

  /// Бекор кардани паёми худ (бо реаксияҳояш).
  // ▶ БЕКОР КАРДАНИ ПАЁМИ ХУД.
  Future<void> unsend(MessageModel m) => _send(() async {
    await _service.deleteMessage(m.id);
    for (final r in reactionsOn(m.id).entries) {
      if (r.key == myId) await _service.deleteMessage(r.value.$2);
    }
  });

  // =================== «МЕНАВИСАД…» ВА «ДИДА ШУД» ===================

  /// Ҳамсуҳбат ҳоло менависад?
  bool theyTyping = false;

  /// То кадом паёми ман ҳамсуҳбат дид (барои «Дида шуд»).
  int seenUpTo = 0;

  // id-и маркерҳои ман, ки бояд нест шаванд.
  final Set<int> _myTypingIds = {};
  bool _iAmTyping = false;
  Timer? _typingStop;
  int _mySeenSent = 0;
  // Вақти аввал дидани маркери «менависад»-и ӯ (кӯҳна → нодида).
  final Map<int, DateTime> _typingSeenAt = {};

  // ▶ Аз паёмҳо ҳолати typing/seen-ро ҳисоб мекунад.
  void _computeSignals() {
    MessageModel? theirTyping;
    MessageModel? theirLast;
    var seen = 0;
    _myTypingIds.clear();
    for (final m in _all.reversed) {
      if (m.userId == myId) {
        if (m.isTyping) _myTypingIds.add(m.id);
        if (m.isSeen && (m.seenTarget ?? 0) > _mySeenSent) {
          _mySeenSent = m.seenTarget ?? 0;
        }
        continue;
      }
      if (m.isTyping) {
        theirTyping ??= m;
      } else if (m.isSeen) {
        final t = m.seenTarget ?? 0;
        if (t > seen) seen = t;
      } else if (!m.isReaction) {
        theirLast ??= m;
      }
    }
    seenUpTo = seen;
    var typing = false;
    if (theirTyping != null &&
        (theirLast == null || theirTyping.id > theirLast.id)) {
      final first = _typingSeenAt.putIfAbsent(theirTyping.id, DateTime.now);
      typing = DateTime.now().difference(first).inSeconds < 30;
    }
    theyTyping = typing;
    _theirLastId = theirLast?.id ?? 0;
  }

  int _theirLastId = 0;

  // ▶ «ДИДА ШУД»: охирин паёми ӯро дидам → маркер + шумораи нахондаҳо.
  Future<void> _sendSeen() async {
    final id = _theirLastId;
    if (id == 0) return;
    await ChatLocalStore.instance.ensureLoaded();
    await ChatLocalStore.instance.markSeen(chatId, id);
    if (id <= _mySeenSent) return;
    _mySeenSent = id;
    final old = [
      for (final m in _all)
        if (m.userId == myId && m.isSeen) m.id,
    ];
    try {
      await _service.sendMessage(chatId, text: MessageModel.encodeSeen(id));
      for (final o in old) {
        await _service.deleteMessage(o);
      }
    } on ApiException {
      _mySeenSent = 0; // дафъаи дигар боз кӯшиш
    }
  }

  // ▶ МАН МЕНАВИСАМ: ҳангоми навиштан маркер; 6 сония хомӯшӣ → нест.
  void onTyping(String text) {
    if (text.trim().isEmpty) {
      stopTyping();
      return;
    }
    _typingStop?.cancel();
    _typingStop = Timer(const Duration(seconds: 6), stopTyping);
    if (_iAmTyping) return;
    _iAmTyping = true;
    _service
        .sendMessage(chatId, text: MessageModel.typingMark)
        .catchError((_) {});
  }

  // ▶ Маркерҳои «менависам»-и маро нест мекунад.
  Future<void> stopTyping() async {
    _typingStop?.cancel();
    if (!_iAmTyping && _myTypingIds.isEmpty) return;
    _iAmTyping = false;
    try {
      final list = await _service.getMessages(chatId);
      for (final m in list) {
        if (m.userId == myId && m.isTyping) {
          await _service.deleteMessage(m.id);
        }
      }
    } on ApiException {
      // Маркери кӯҳна 30 сония баъд худаш нодида мешавад.
    }
  }

  // =================== ҶАВОБ ВА FORWARD ===================

  /// Ба кадом паём ҷавоб медиҳем (сатри болои майдони навиштан).
  MessageModel? replyingTo;

  // ▶ «Ҷавоб додан» → иқтибос дар болои майдон.
  void setReply(MessageModel? m) {
    replyingTo = m;
    update();
  }

  // ▶ FORWARD: паём (матн ва/ё файл) ба чатҳои интихобшуда.
  Future<bool> forward(MessageModel m, List<int> chatIds) async {
    try {
      final text = MessageModel.encodeForward(m.body);
      for (final id in chatIds) {
        if (m.hasFile) {
          final bytes = await _service.downloadFile(m.file);
          await _service.sendMessage(
            id,
            text: text,
            file: bytes == null
                ? null
                : ApiFile(field: 'File', fileName: m.file, bytes: bytes),
          );
        } else {
          await _service.sendMessage(id, text: text);
        }
      }
      return true;
    } on ApiException catch (e) {
      sendError = e.message;
      update();
      return false;
    }
  }

  /// Чатҳо барои интихоб дар «Фиристодан ба…».
  Future<List<ChatModel>> chatsForForward() async {
    try {
      final list = await _service.getChats();
      final seen = <String>{};
      return list.where((c) => seen.add(c.userId)).toList();
    } on ApiException {
      return const [];
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _typingStop?.cancel();
    if (_iAmTyping) unawaited(stopTyping());
    super.dispose();
  }
}
