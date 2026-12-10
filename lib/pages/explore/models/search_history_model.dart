import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Таърихи матн: `/User/get-search-histories` → `{ id, text }`.
class SearchHistoryModel {
  SearchHistoryModel({required this.id, required this.text});

  final int id;
  final String text;

  factory SearchHistoryModel.fromJson(Map<String, dynamic> json) =>
      SearchHistoryModel(
        id: JsonReader.integer(json, const ['id']),
        text: JsonReader.string(json, const ['text']),
      );
}

/// Таърихи корбарон: `/User/get-user-search-histories` →
/// `{ id, users: { id, avatar, fullName, subscribersCount, userName } }`.
class UserHistoryModel {
  UserHistoryModel({required this.id, required this.user});

  final int id;
  final SearchUserModel user;

  factory UserHistoryModel.fromJson(Map<String, dynamic> json) =>
      UserHistoryModel(
        id: JsonReader.integer(json, const ['id']),
        user: SearchUserModel.fromJson(
          JsonReader.map(json['users'] ?? json['user']),
        ),
      );
}
