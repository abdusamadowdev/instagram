import 'package:image_picker/image_picker.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/shared/api/api_file.dart';

/// Интихоби расм/видео аз галерея ё камера.
class MediaPicker {
  MediaPicker._();

  static final ImagePicker _picker = ImagePicker();

  static PickedMediaModel _model(XFile f) =>
      PickedMediaModel(path: f.path, name: f.name);

  /// Як расм → [ApiFile] (расми профил, story).
  static Future<ApiFile?> image(String field, {bool camera = false}) async {
    final file = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1440,
      imageQuality: 88,
    );
    return file == null ? null : _model(file).toApiFile(field);
  }

  /// Галерея: Reels — як видео, История — расмҳо, Публикация — расм ва видео.
  static Future<List<PickedMediaModel>> gallery(CreateMode mode) async {
    switch (mode) {
      case CreateMode.reel:
        final v = await _picker.pickVideo(source: ImageSource.gallery);
        return v == null ? const [] : [_model(v)];
      case CreateMode.story:
        final list = await _picker.pickMultiImage(
          maxWidth: 1440,
          imageQuality: 88,
        );
        return list.map(_model).toList();
      case CreateMode.post:
        final list = await _picker.pickMultipleMedia(
          maxWidth: 1440,
          imageQuality: 88,
        );
        return list.map(_model).toList();
    }
  }

  /// Камера: Reels — видео, дигар — расм.
  static Future<PickedMediaModel?> camera(CreateMode mode) async {
    final f = mode == CreateMode.reel
        ? await _picker.pickVideo(source: ImageSource.camera)
        : await _picker.pickImage(
            source: ImageSource.camera,
            maxWidth: 1440,
            imageQuality: 88,
          );
    return f == null ? null : _model(f);
  }
}
