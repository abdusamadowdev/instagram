// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЯК ПАЁМ (/Chat/get-chat-by-id).
// Реаксия = паёми махсуси «💟react:<id>:<emoji>» (isReaction, reactionTarget, reactionEmoji).
// Овоз = «🎤voice:<сонияҳо>» + файли аудио (isVoice, voiceSeconds).
// isImage — сурат аз рӯи васеъшавии файл; preview() — матн барои рӯйхати чатҳо.
// Маркерҳои пинҳон: «⌨typing» (менависад), «👁seen:<id>» (дида шуд).
// Reply: «↪ #<id> user: иқтибос\nматн»; Forward: «⏩fwd\nматн»; body — матни тоза.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:team3/shared/helpers/json_reader.dart';

/// Як паём аз `/Chat/get-chat-by-id`.
///
/// Сервер реаксия надорад, бинобар ин реаксия ҳамчун паёми махсус фиристода
/// мешавад: `💟react:<messageId>:<emoji>`. Чунин паём дар чат ҳамчун ҳубоб
/// нишон дода намешавад, балки дар зери паёми [reactionTarget] меистад.
class MessageModel {
  MessageModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.file,
    required this.sentAt,
  });

  static const String reactionMark = '💟react:';

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String text;
  final String file;
  final DateTime? sentAt;

  // ▶ JSON → паём.
  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: JsonReader.integer(json, const ['messageId', 'id']),
    userId: JsonReader.string(json, const ['userId', 'sendUserId']),
    userName: JsonReader.string(json, const ['userName']),
    userImage: JsonReader.string(json, const ['userImage']),
    text: JsonReader.string(json, const ['messageText', 'text']),
    file: JsonReader.string(json, const ['file', 'fileName']),
    sentAt: JsonReader.date(json, const [
      'sendMassageDate',
      'sendMessageDate',
      'createdAt',
    ])?.toLocal(),
  );

  // ▶ Матни реаксия: «💟react:<id>:<emoji>».
  static String encodeReaction(int messageId, String emoji) =>
      '$reactionMark$messageId:$emoji';

  // ▶ Ин паём реаксия аст?
  bool get isReaction => text.startsWith(reactionMark);

  // ----- ПОСТ / REEL, КИ БА ЧАТ ФИРИСТОДА ШУД -----
  // Матн: «🔗share:<post|reel>:<postId>» — дар чат ҳамчун корт нишон дода мешавад.
  static const String shareMark = '🔗share:';

  static String encodeShare({required bool reel, required int postId}) =>
      '$shareMark${reel ? 'reel' : 'post'}:$postId';

  // Ду формат фаҳмида мешавад:
  //  «🔗share:reel:46»        — ҳамин барнома;
  //  «🔗reel:46:<соҳиб>\nматн» — барномаи шахсии Sino (ҳамон сервер).
  // Сатри аввал: [навъ, id].
  List<String>? get _share {
    final line = text.split('\n').first.trim();
    // Бе 🔗 ҳам («reel:32») — формати сеюм.
    var p = (line.startsWith('🔗') ? line.substring('🔗'.length) : line).split(
      ':',
    );
    if (p.isNotEmpty && p.first == 'share') p = p.sublist(1);
    if (p.length < 2 || (p[0] != 'reel' && p[0] != 'post')) return null;
    return int.tryParse(p[1].trim()) == null ? null : p;
  }

  // ▶ Ин паём пост/reel-и фиристодашуда аст?
  bool get isShare => _share != null;

  bool get shareIsReel => _share?.first == 'reel';

  int? get sharePostId {
    final p = _share;
    return p == null ? null : int.tryParse(p[1].trim());
  }

  // ----- INSTANT (сурати лаҳзаина, 24 соат) -----
  // Матн: «📸instant:<groupId>:<caption>» + файл. Як instant ба ҳамаи
  // ҳамсуҳбатон фиристода мешавад; groupId онҳоро дар архив якҷоя мекунад.
  static const String instantMark = '📸instant:';
  static const Duration instantLife = Duration(hours: 24);

  static String encodeInstant(String groupId, String caption) =>
      '$instantMark$groupId:${caption.trim()}';

  // ▶ Ин паём instant аст?
  // Акси фаврии барномаи шахсӣ: «⚡instant» + имзо дар сатри дуюм.
  bool get isInstant =>
      text.startsWith(instantMark) || text.startsWith('⚡instant');

  String get instantGroup {
    if (!isInstant) return '';
    if (text.startsWith('⚡instant')) return 'p$id';
    final rest = text.substring(instantMark.length);
    final i = rest.indexOf(':');
    return i < 0 ? rest : rest.substring(0, i);
  }

  String get instantCaption {
    if (!isInstant) return '';
    if (text.startsWith('⚡instant')) {
      return text.contains('\n') ? text.substring(text.indexOf('\n') + 1) : '';
    }
    final rest = text.substring(instantMark.length);
    final i = rest.indexOf(':');
    return i < 0 ? '' : rest.substring(i + 1);
  }

  /// Instant ҳанӯз зинда аст (камтар аз 24 соат)?
  bool get instantAlive =>
      sentAt == null || DateTime.now().difference(sentAt!) < instantLife;

  /// Матни паёми овозӣ: «🎤voice:<сонияҳо>» + файли аудио.
  static String encodeVoice(int seconds) => '$voiceMark:$seconds';

  // ----- «МЕНАВИСАД…» ВА «ДИДА ШУД» -----
  // API инро надорад, бинобар ин паёмҳои пинҳон фиристода мешаванд
  // (дар чат ҳамчун ҳубоб нишон дода намешаванд):
  //  «⌨typing»        — ман ҳоло менависам (пас нест карда мешавад);
  //  «👁seen:<msgId>» — ман то ҳамин паём дидам.
  static const String typingMark = '⌨typing';
  static const String seenMark = '👁seen:';

  static String encodeSeen(int messageId) => '$seenMark$messageId';

  // Клавиатура/сервер метавонад «️» (вариант-селектор) илова кунад.
  String get _plain => text.replaceAll('️', '').trim();

  // ▶ Маркери «менависад»?
  bool get isTyping => _plain.startsWith(typingMark);

  // ▶ Маркери «дида шуд»?
  bool get isSeen => _plain.startsWith(seenMark);

  /// То кадом паём дида шуд.
  int? get seenTarget =>
      isSeen ? int.tryParse(_plain.substring(seenMark.length).trim()) : null;

  /// Паёми хизматии пинҳон (typing / seen / занг).
  /// «📞call:…» — пайвастшавии зангҳои барномаи шахсӣ (SDP) — дар чат намоён нест.
  bool get isSignal => isTyping || isSeen || isNote || (isCall && !isCallLog);

  // ----- НИШОНАҲОИ БАРНОМАИ ШАХСӢ (то ҳамчун «код» намоён нашаванд) -----
  // «📝note:{…}»  — заметка (пинҳон);
  // «🎨theme:<ном>», «🖼bg:<ном>» — мавзӯъ/фони чат → сатри системавӣ;
  // «📍loc:lat,lng\nном» — ҷойгиршавӣ.
  bool get isNote => _plain.startsWith('📝note:');
  bool get isThemeChange => _plain.startsWith('🎨theme:');
  bool get isBackgroundChange => _plain.startsWith('🖼bg:');
  bool get isLocation => text.startsWith('📍loc:');

  /// Сатри системавӣ (бе ҳубоб): «… мавзӯи чатро иваз кард».
  bool get isSystem => isThemeChange || isBackgroundChange;

  /// Координатҳо аз «📍loc:lat,lng».
  (double, double)? get location {
    if (!isLocation) return null;
    final p = _firstLine.substring('📍loc:'.length).split(',');
    if (p.length != 2) return null;
    final lat = double.tryParse(p[0]);
    final lng = double.tryParse(p[1]);
    return lat == null || lng == null ? null : (lat, lng);
  }

  // ▶ ЗАНГ (аз барномаи дигар): «📞call:<id>:offer|answer|end|decline|log:…».
  static const String callMark = '📞call:';
  bool get isCall => _plain.startsWith(callMark);
  List<String> get _callParts =>
      _plain.split('\n').first.substring(callMark.length).split(':');
  bool get isCallLog =>
      isCall &&
      _callParts.length > 1 &&
      (_callParts[1] == 'log' || _callParts[1] == 'start');

  // ▶ «📞 Видеозанг · 2:15» / «бепосух».
  String get callLogText {
    final p = _callParts;
    final name = p.length > 2 && p[2] == 'v' ? 'Видеозанг' : 'Занги овозӣ';
    if (p.length > 1 && p[1] == 'start') return '📞 $name сар шуд';
    final secs = p.length > 3 ? int.tryParse(p[3]) ?? 0 : 0;
    if (secs <= 0) return '📞 $name · бепосух';
    return '📞 $name · ${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';
  }

  // ----- ҶАВОБ (REPLY) -----
  // Сатри аввал: «↪ #<id> <userName>: <иқтибос>», баъд матни ҷавоб.
  static const String replyMark = '↪ ';

  // ▶ Матни ҷавоб бо иқтибос.
  static String encodeReply(MessageModel to, String text) {
    final q = to.body.isNotEmpty
        ? to.body
        : to.preview(mine: false).replaceFirst('Шумо: ', '');
    final one = q.replaceAll('\n', ' ');
    final short = one.length > 60 ? '${one.substring(0, 60)}…' : one;
    return '$replyMark#${to.id} ${to.userName}: $short\n$text';
  }

  // ▶ Ин паём ҷавоб аст?
  bool get isReply => text.startsWith(replyMark) && text.contains('\n');

  /// Иқтибос: (id-и паёми аслӣ, муаллиф, матн).
  ({int? id, String user, String quote})? get replyTo {
    if (!isReply) return null;
    var line = _firstLine.substring(replyMark.length);
    int? id;
    if (line.startsWith('#')) {
      final sp = line.indexOf(' ');
      if (sp > 1) {
        id = int.tryParse(line.substring(1, sp));
        line = line.substring(sp + 1);
      }
    }
    final i = line.indexOf(': ');
    return i < 0
        ? (id: id, user: '', quote: line)
        : (id: id, user: line.substring(0, i), quote: line.substring(i + 2));
  }

  // ----- ФИРИСТОДАШУДА (FORWARD) -----
  // Сатри аввал «⏩fwd», баъд матни аслӣ. Болои ҳубоб: «Фиристодашуда».
  static const String forwardMark = '⏩fwd';

  static String encodeForward(String body) =>
      body.isEmpty ? forwardMark : '$forwardMark\n$body';

  // ▶ Ин паём forward аст?
  bool get isForwarded => text.startsWith(forwardMark);

  String get _firstLine =>
      text.contains('\n') ? text.substring(0, text.indexOf('\n')) : text;

  String get _afterFirstLine =>
      text.contains('\n') ? text.substring(text.indexOf('\n') + 1) : '';

  // ▶ МАТНИ ТОЗА (бе аломатҳои reply / forward).
  String get body {
    if (isCallLog) return callLogText;
    if (isThemeChange) return '🎨 Мавзӯи чат иваз шуд';
    if (isBackgroundChange) return '🖼 Фони чат иваз шуд';
    if (isLocation) {
      final l = location;
      final name = _afterFirstLine.trim();
      return '📍 ${name.isEmpty ? 'Ҷойгиршавӣ' : name}'
          '${l == null ? '' : '\n${l.$1.toStringAsFixed(5)}, ${l.$2.toStringAsFixed(5)}'}';
    }
    if (isInstant) return instantCaption;
    var b = text;
    if (isForwarded || isReply) b = _afterFirstLine;
    // Нишонаҳои «🎤voice» / «🎬video» (аз барномаи шахсӣ) нишон дода намешаванд.
    if (!b.contains(voiceMark) && !b.contains('🎬video')) return b;
    return b
        .split('\n')
        .where((l) => !l.startsWith(voiceMark) && !l.startsWith('🎬video'))
        .join('\n')
        .trim();
  }

  /// Ба кадом паём реаксия гузошта шуд.
  int? get reactionTarget {
    if (!isReaction) return null;
    final rest = text.substring(reactionMark.length);
    return int.tryParse(rest.split(':').first);
  }

  String get reactionEmoji {
    if (!isReaction) return '';
    final rest = text.substring(reactionMark.length);
    final i = rest.indexOf(':');
    return i < 0 ? '' : rest.substring(i + 1).trim();
  }

  bool get hasFile => file.isNotEmpty;

  /// Дар чат танҳо сурат фиристода мешавад, вале сервер номро ба GUID иваз
  /// мекунад (баъзан бе `.jpg`). Бинобар ин ҳар файл сурат ҳисоб мешавад,
  /// магар он ки васеъшавиаш аниқ видео/ҳуҷҷат бошад.
  // ----- ПАЁМИ ОВОЗӢ -----
  // Барномаи шахсӣ нишонаи «🎤voice:<сония>» мегузорад (сервер номи файлро
  // бе васеъшавӣ нигоҳ медорад). Ё васеъшавии аудио: wav/m4a/aac/ogg/mp3/opus.
  static const String voiceMark = '🎤voice';

  // ▶ Ин паём овоз аст?
  // ▶ Ин паём видео аст? (нишонаи «🎬video» ё васеъшавии видео)
  bool get isVideo {
    if (!hasFile || isVoice) return false;
    if (text.contains('🎬video')) return true;
    final f = file.toLowerCase().split('?').first;
    return const [
      '.mp4',
      '.mov',
      '.m4v',
      '.webm',
      '.3gp',
      '.avi',
      '.mkv',
    ].any(f.endsWith);
  }

  bool get isVoice {
    if (!hasFile) return false;
    if (text.contains(voiceMark)) return true;
    final f = file.toLowerCase().split('?').first;
    return const [
      '.wav',
      '.m4a',
      '.aac',
      '.ogg',
      '.mp3',
      '.opus',
    ].any(f.endsWith);
  }

  /// Давомнокӣ аз нишона (сония).
  int? get voiceSeconds {
    final i = text.indexOf('$voiceMark:');
    if (i < 0) return null;
    final rest = text.substring(i + voiceMark.length + 1).split('\n').first;
    return int.tryParse(rest.trim());
  }

  // ▶ Файл сурат аст?
  bool get isImage {
    if (isVoice) return false;
    final f = file.toLowerCase().split('?').first;
    final slash = f.lastIndexOf('/');
    final name = slash < 0 ? f : f.substring(slash + 1);
    final dot = name.lastIndexOf('.');
    if (dot < 0) return true;
    return !const {
      'mp4', 'mov', 'm4v', 'webm', '3gp', 'avi', 'mkv', //
      'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx',
      'txt', 'zip', 'rar', '7z', 'apk', 'mp3', 'wav', 'ogg', 'm4a',
    }.contains(name.substring(dot + 1));
  }

  /// Матн барои рӯйхати чатҳо.
  // ▶ Матни кӯтоҳ барои рӯйхати чатҳо.
  String preview({required bool mine}) {
    final who = mine ? 'Шумо: ' : '';
    if (isReaction) {
      return mine
          ? 'Шумо $reactionEmoji гузоштед'
          : 'Ба паёми шумо $reactionEmoji гузошт';
    }
    if (isInstant) return '${who}Instant 📸';
    if (isVoice) return '${who}Паёми овозӣ 🎤';
    if (isVideo) return '${who}Видео 🎬';
    if (isShare) return shareIsReel ? '${who}Reel 🎬' : '$whoПост 🖼';
    if (hasFile && body.isEmpty) {
      return isImage ? '$whoСурат 📷' : '$whoФайл 📎';
    }
    return '$who$body';
  }
}
