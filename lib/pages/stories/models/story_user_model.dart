import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Як доира дар сатри stories: корбар + stories-и ӯ.
/// Шакли ҷавоби `/Story/get-stories`-ро дар Swagger санҷед ва инро мувофиқ кунед.
class StoryUserModel {
  StoryUserModel({
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.stories,
  });

  final String userId;
  final String userName;
  final String userImage;
  final List<StoryModel> stories;

  factory StoryUserModel.fromJson(Map<String, dynamic> json) => StoryUserModel(
    userId: JsonReader.string(json, const ['userId']),
    userName: JsonReader.string(json, const ['userName']),
    userImage: JsonReader.string(json, const [
      'userImage',
      'userPhoto',
      'userAvatar',
    ]),
    stories: JsonReader.list(json['stories']).map(StoryModel.fromJson).toList(),
  );
}
