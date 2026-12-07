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

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    final viewer = JsonReader.map(json['viewerDto']);
    return StoryModel(
      id: JsonReader.integer(json, const ['id']),
      fileName: JsonReader.string(json, const ['fileName']),
      postId: JsonReader.integer(json, const ['postId']),
      createdAt: JsonReader.date(json, const ['createAt']),
      userId: JsonReader.string(json, const ['userId']),
      userName: JsonReader.string(viewer, const ['userName']),
      userAvatar: JsonReader.string(json, const ['userAvatar']),
      viewCount: JsonReader.integer(viewer, const ['viewCount']),
      likeCount: JsonReader.integer(viewer, const ['viewLike']),
    );
  }
}
