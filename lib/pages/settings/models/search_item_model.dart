import 'package:team3/shared/helpers/json_reader.dart';

/// Як сатр дар «Недавние поисковые запросы»: матн ё корбар.
class SearchItemModel {
  const SearchItemModel({
    required this.id,
    required this.text,
    required this.isUser,
  });

  final int id;
  final String text;
  final bool isUser;

  factory SearchItemModel.fromText(Map<String, dynamic> json) =>
      SearchItemModel(
        id: JsonReader.integer(json, const ['id']),
        text: JsonReader.string(json, const ['text']),
        isUser: false,
      );

  factory SearchItemModel.fromUser(Map<String, dynamic> json) {
    final user = JsonReader.map(json['users']);
    final name = JsonReader.string(json, const ['userName', 'text']);
    return SearchItemModel(
      id: JsonReader.integer(json, const ['id']),
      text: name.isNotEmpty
          ? name
          : JsonReader.string(user, const ['userName']),
      isUser: true,
    );
  }
}
