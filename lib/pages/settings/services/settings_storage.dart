import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/settings/models/settings_user_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Танзимоте, ки сервер endpoint надорад (уведомления, закрытый профиль,
/// близкие друзья ...), дар телефон нигоҳ дошта мешаванд — барои ҳар корбар алоҳида.
class SettingsStorage {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  String _k(String key) => 'settings.${TokenStorage.userId}.$key';

  Future<bool> getBool(String key, {bool fallback = false}) async =>
      (await _prefs).getBool(_k(key)) ?? fallback;

  Future<void> setBool(String key, bool value) async =>
      (await _prefs).setBool(_k(key), value);

  Future<String?> getString(String key) async =>
      (await _prefs).getString(_k(key));

  Future<void> setString(String key, String value) async =>
      (await _prefs).setString(_k(key), value);

  Future<List<String>> getList(String key) async =>
      (await _prefs).getStringList(_k(key)) ?? const [];

  Future<void> setList(String key, List<String> value) async =>
      (await _prefs).setStringList(_k(key), value);

  Future<List<SettingsUserModel>> getUsers(String key) async {
    final raw = await getList(key);
    return [
      for (final s in raw)
        if (jsonDecode(s) case final Map<String, dynamic> map)
          SettingsUserModel.fromJson(map),
    ];
  }

  Future<void> setUsers(String key, List<SettingsUserModel> users) =>
      setList(key, [for (final u in users) jsonEncode(u.toJson())]);
}
