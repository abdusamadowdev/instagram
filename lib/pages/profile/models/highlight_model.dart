import 'package:team3/shared/helpers/json_reader.dart';

/// Як story аз `/Story/get-my-stories` (барои «Актуальное»).
class ProfileStoryModel {
  const ProfileStoryModel({
    required this.id,
    required this.file,
    required this.createdAt,
  });

  final int id;
  final String file;
  final DateTime? createdAt;

  factory ProfileStoryModel.fromJson(Map<String, dynamic> json) =>
      ProfileStoryModel(
        id: JsonReader.integer(json, const ['id', 'storyId']),
        file: JsonReader.string(json, const ['fileName', 'image', 'file']),
        createdAt: JsonReader.date(json, const ['createAt', 'createdAt']),
      );
}

/// «Актуальное» — гурӯҳи stories бо ном (доираҳо зери биография).
/// Сервер endpoint надорад — дар телефон нигоҳ дошта мешавад.
class HighlightModel {
  const HighlightModel({
    required this.id,
    required this.title,
    required this.files,
  });

  final int id;
  final String title;

  /// Номи файлҳои stories дар сервер.
  final List<String> files;

  String get cover => files.isEmpty ? '' : files.first;

  factory HighlightModel.fromJson(Map<String, dynamic> json) => HighlightModel(
    id: JsonReader.integer(json, const ['id']),
    title: JsonReader.string(json, const ['title']),
    files: JsonReader.strings(json, const ['files']),
  );

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'files': files};
}

/// «Объявление» — продвижение публикации (дар телефон нигоҳ дошта мешавад).
class PromotionModel {
  const PromotionModel({
    required this.postId,
    required this.image,
    required this.goal,
    required this.budget,
    required this.days,
    required this.createdAt,
  });

  final int postId;
  final String image;
  final String goal;

  /// Доллар дар як рӯз.
  final int budget;
  final int days;
  final DateTime createdAt;

  int get total => budget * days;

  bool get isActive =>
      DateTime.now().isBefore(createdAt.add(Duration(days: days)));

  factory PromotionModel.fromJson(Map<String, dynamic> json) => PromotionModel(
    postId: JsonReader.integer(json, const ['postId']),
    image: JsonReader.string(json, const ['image']),
    goal: JsonReader.string(json, const ['goal']),
    budget: JsonReader.integer(json, const ['budget']),
    days: JsonReader.integer(json, const ['days']),
    createdAt: JsonReader.date(json, const ['createdAt']) ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'postId': postId,
    'image': image,
    'goal': goal,
    'budget': budget,
    'days': days,
    'createdAt': createdAt.toIso8601String(),
  };
}
