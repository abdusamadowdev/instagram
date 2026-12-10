import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Катак дар «Сохраненное», «Публикации», «Reels» ва «Архив».
class SettingsPostModel {
  SettingsPostModel({
    required this.id,
    required this.postId,
    required this.file,
    required this.createdAt,
  });

  /// id-и худи объект (пост ё story).
  final int id;

  /// Барои кушодани пост (дар «Сохраненное» ва story метавонад фарқ кунад).
  final int postId;
  final String file;
  final DateTime? createdAt;

  bool get isVideo => ApiConfig.isVideo(file);

  /// Пост: `/Post/get-my-posts`, `/UserProfile/get-post-favorites`.
  factory SettingsPostModel.fromPost(Map<String, dynamic> json) {
    final files = JsonReader.strings(json, const ['images', 'files']);
    final id = JsonReader.integer(json, const ['postId', 'id']);
    return SettingsPostModel(
      id: id,
      postId: id,
      file: files.isEmpty ? '' : files.first,
      createdAt: JsonReader.date(json, const [
        'datePublished',
        'createdAt',
        'createAt',
      ]),
    );
  }

  /// Story: `/Story/get-my-stories`.
  factory SettingsPostModel.fromStory(Map<String, dynamic> json) =>
      SettingsPostModel(
        id: JsonReader.integer(json, const ['id', 'storyId']),
        postId: JsonReader.integer(json, const ['postId']),
        file: JsonReader.string(json, const ['fileName', 'image', 'file']),
        createdAt: JsonReader.date(json, const ['createAt', 'createdAt']),
      );
}
