// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЯК ПАЁМ (/Chat/get-chat-by-id).
// Реаксия = паёми махсуси «💟react:<id>:<emoji>» (isReaction, reactionTarget, reactionEmoji).
// isImage — сурат аз рӯи васеъшавии файл; preview() — матн барои рӯйхати чатҳо.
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

  // ▶ Ин паём пост/reel-и фиристодашуда аст?
  bool get isShare => text.startsWith(shareMark) && sharePostId != null;

  bool get shareIsReel => text.startsWith('${shareMark}reel:');

  int? get sharePostId {
    if (!text.startsWith(shareMark)) return null;
    return int.tryParse(text.split(':').last.trim());
  }

  // ----- INSTANT (сурати лаҳзаина, 24 соат) -----
  // Матн: «📸instant:<groupId>:<caption>» + файл. Як instant ба ҳамаи
  // ҳамсуҳбатон фиристода мешавад; groupId онҳоро дар архив якҷоя мекунад.
  static const String instantMark = '📸instant:';
  static const Duration instantLife = Duration(hours: 24);

  static String encodeInstant(String groupId, String caption) =>
      '$instantMark$groupId:${caption.trim()}';

  // ▶ Ин паём instant аст?
  bool get isInstant => text.startsWith(instantMark);

  String get instantGroup {
    if (!isInstant) return '';
    final rest = text.substring(instantMark.length);
    final i = rest.indexOf(':');
    return i < 0 ? rest : rest.substring(0, i);
  }

  String get instantCaption {
    if (!isInstant) return '';
    final rest = text.substring(instantMark.length);
    final i = rest.indexOf(':');
    return i < 0 ? '' : rest.substring(i + 1);
  }

  /// Instant ҳанӯз зинда аст (камтар аз 24 соат)?
  bool get instantAlive =>
      sentAt == null || DateTime.now().difference(sentAt!) < instantLife;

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
  // ▶ Файл сурат аст?
  bool get isImage {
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
    if (isShare) return shareIsReel ? '${who}Reel 🎬' : '$whoПост 🖼';
    if (hasFile && text.isEmpty) {
      return isImage ? '$whoСурат 📷' : '$whoФайл 📎';
    }
    return '$who$text';
  }
}
