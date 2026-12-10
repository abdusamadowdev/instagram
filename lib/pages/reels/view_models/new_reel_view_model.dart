import 'dart:typed_data';

import 'package:team3/pages/reels/services/reels_service.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// Боргузории reel-и нав: як видео + матн.
class NewReelViewModel extends BaseViewModel {
  NewReelViewModel({ReelsService? service})
    : _service = service ?? ReelsService();

  final ReelsService _service;

  ApiFile? video;

  bool get canShare => video != null && !isLoading;

  /// Андозаи видео барои нишон додан, масалан «12.4 MB».
  String get sizeLabel {
    final bytes = video?.bytes.length ?? 0;
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void setVideo(String fileName, Uint8List bytes) {
    video = ApiFile(field: 'Images', fileName: fileName, bytes: bytes);
    update();
  }

  void clearVideo() {
    video = null;
    update();
  }

  Future<bool> share(String content) => run(
    () => _service.addReel(
      video: video!,
      content: content.trim().isEmpty ? null : content.trim(),
    ),
  );
}
