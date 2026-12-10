import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Як катак дар grid-и профил.
class ProfilePostModel {
  ProfilePostModel({required this.id, required this.files});

  final int id;
  final List<String> files;

  String get image => files.isEmpty ? '' : files.first;

  /// Reels — пост, ки файли аввалаш видео аст.
  bool get isVideo => ApiConfig.isVideo(image);

  bool get isCarousel => files.length > 1;

  factory ProfilePostModel.fromJson(Map<String, dynamic> json) =>
      ProfilePostModel(
        id: JsonReader.integer(json, const ['postId', 'id']),
        files: JsonReader.strings(json, const ['images', 'files']),
      );
}
