import 'package:team3/shared/helpers/json_reader.dart';

/// Касе, ки reel-ро ба ӯ фиристодан мумкин аст (аз чатҳо ё ҷустуҷӯ).
class ShareTargetModel {
  const ShareTargetModel({
    required this.userId,
    required this.userName,
    required this.fullName,
    required this.image,
  });

  final String userId;
  final String userName;
  final String fullName;
  final String image;

  /// /Chat/get-chats: ҳамсуҳбат он касест, ки ман нестам.
  factory ShareTargetModel.fromChatJson(
    Map<String, dynamic> json,
    String myUserId,
  ) {
    final iAmSender = JsonReader.string(json, const ['sendUserId']) == myUserId;
    final side = iAmSender ? 'receive' : 'send';
    return ShareTargetModel(
      userId: JsonReader.string(json, ['${side}UserId', 'userId']),
      userName: JsonReader.string(json, ['${side}UserName', 'userName']),
      fullName: '',
      image: JsonReader.string(json, ['${side}UserImage', 'userImage']),
    );
  }

  /// /User/get-users
  factory ShareTargetModel.fromUserJson(Map<String, dynamic> json) =>
      ShareTargetModel(
        userId: JsonReader.string(json, const ['id', 'userId']),
        userName: JsonReader.string(json, const ['userName']),
        fullName: JsonReader.string(json, const ['fullName']),
        image: JsonReader.string(json, const ['avatar', 'image', 'userImage']),
      );
}
