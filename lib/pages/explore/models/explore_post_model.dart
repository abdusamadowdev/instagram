import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Як катак дар тӯри Explore — танҳо он чи барои grid лозим аст.
///
/// Ҷавоби воқеии `/Post/get-posts` (санҷида шуд):
/// `{ postId, images: ["a.jpg", ...], postView, ... }`
class ExplorePostModel {
  ExplorePostModel({
    required this.id,
    required this.image,
    required this.imageCount,
    required this.viewCount,
  });

  final int id;

  /// Номи файли аввал (расм ё видео).
  final String image;
  final int imageCount;
  final int viewCount;

  bool get isVideo => ApiConfig.isVideo(image);

  factory ExplorePostModel.fromJson(Map<String, dynamic> json) {
    final images = JsonReader.strings(json, const ['images', 'files']);
    return ExplorePostModel(
      id: JsonReader.integer(json, const ['postId', 'id']),
      image: images.isEmpty ? '' : images.first,
      imageCount: images.length,
      viewCount: JsonReader.integer(json, const ['postView', 'viewCount']),
    );
  }
}
