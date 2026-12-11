import 'package:team3/shared/helpers/json_reader.dart';

/// Аз схемаи Swagger `GetStoryDto`:
/// id, fileName, postId, createAt, userId, userAvatar, viewerDto{userName,name,viewCount,viewLike}.
class StoryModel {
  StoryModel({
    required this.id,
    required this.fileName,
    required this.postId,
    required this.createdAt,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.viewCount,
    required this.likeCount,
  });

  final int id;
  final String fileName;
  final int postId;
  final DateTime? createdAt;
  final String userId;
  final String userName;
  final String userAvatar;
  final int viewCount;
  final int likeCount;

  /// Story 24 соат зинда аст (мисли Instagram). Сервер кӯҳнаҳоро ҳам
  /// мефиристад — онҳоро нишон намедиҳем. Агар вақт бе минтақа ояд (UTC ё
  /// маҳаллӣ — маълум нест), ҳолати мусоидтаринро мегирем.
  bool get isActive {
    final c = createdAt;
    if (c == null) return true;
    // Бе минтақа: ҳамчун UTC ҳам месанҷем ва дертаринашро мегирем.
    final asUtc = DateTime.utc(
      c.year,
      c.month,
      c.day,
      c.hour,
      c.minute,
      c.second,
    );
    final later = c.isUtc || c.isAfter(asUtc) ? c : asUtc;
    return DateTime.now().difference(later) < const Duration(hours: 24);
  }

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    final viewer = JsonReader.map(json['viewerDto']);
    final name = JsonReader.string(json, const ['userName', 'name']);
    return StoryModel(
      id: JsonReader.integer(json, const ['id', 'storyId']),
      fileName: JsonReader.string(json, const ['fileName', 'image', 'file']),
      postId: JsonReader.integer(json, const ['postId']),
      createdAt: JsonReader.date(json, const ['createAt', 'createdAt']),
      userId: JsonReader.string(json, const ['userId']),
      userName: name.isNotEmpty
          ? name
          : JsonReader.string(viewer, const ['userName', 'name']),
      userAvatar: JsonReader.string(json, const [
        'userAvatar',
        'userImage',
        'userPhoto',
      ]),
      viewCount: JsonReader.integer(viewer, const ['viewCount']),
      likeCount: JsonReader.integer(viewer, const ['viewLike']),
    );
  }
}
