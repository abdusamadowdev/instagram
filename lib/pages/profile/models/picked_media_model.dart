import 'dart:io';

import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Чӣ сохта мешавад: видео Reels, публикация ё история.
enum CreateMode { reel, post, story }

/// Расм ё видеое, ки аз телефон интихоб шуд (файл дар телефон).
class PickedMediaModel {
  const PickedMediaModel({required this.path, required this.name});

  final String path;
  final String name;

  bool get isVideo => ApiConfig.isVideo(name.isEmpty ? path : name);

  bool get exists => File(path).existsSync();

  Future<ApiFile> toApiFile(String field) async => ApiFile(
    field: field,
    fileName: name,
    bytes: await File(path).readAsBytes(),
  );

  factory PickedMediaModel.fromJson(Map<String, dynamic> json) =>
      PickedMediaModel(
        path: JsonReader.string(json, const ['path']),
        name: JsonReader.string(json, const ['name']),
      );

  Map<String, dynamic> toJson() => {'path': path, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is PickedMediaModel && other.path == path;

  @override
  int get hashCode => path.hashCode;
}

/// «Черновик»: медиа + подпись, дар телефон нигоҳ дошта мешавад.
class PostDraftModel {
  const PostDraftModel({
    required this.mode,
    required this.media,
    required this.caption,
    required this.createdAt,
  });

  final CreateMode mode;
  final List<PickedMediaModel> media;
  final String caption;
  final DateTime createdAt;

  factory PostDraftModel.fromJson(Map<String, dynamic> json) => PostDraftModel(
    mode: json['mode'] == 'reel' ? CreateMode.reel : CreateMode.post,
    media: JsonReader.list(json['media'])
        .map(PickedMediaModel.fromJson)
        .toList(),
    caption: JsonReader.string(json, const ['caption']),
    createdAt: JsonReader.date(json, const ['createdAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'mode': mode == CreateMode.reel ? 'reel' : 'post',
    'media': [for (final m in media) m.toJson()],
    'caption': caption,
    'createdAt': createdAt.toIso8601String(),
  };
}
