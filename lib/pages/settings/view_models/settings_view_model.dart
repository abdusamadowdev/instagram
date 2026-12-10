import 'package:team3/pages/settings/models/settings_config.dart';
import 'package:team3/pages/settings/services/settings_service.dart';
import 'package:team3/pages/settings/services/settings_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// Экрани асосии «Настройки и действия»: ҷустуҷӯ, рақамҳои паҳлӯ, выход.
class SettingsViewModel extends BaseViewModel {
  SettingsViewModel({SettingsService? service, SettingsStorage? storage})
    : _service = service ?? SettingsService(),
      _storage = storage ?? SettingsStorage();

  final SettingsService _service;
  final SettingsStorage _storage;

  String query = '';
  bool isPrivate = false;
  bool limitsOn = false;
  int closeFriends = 0;
  int blocked = 0;
  int favorites = 0;
  int muted = 0;

  /// Қиматҳои паҳлӯи сатрҳо («Доступен всем», «2» ...). Пас аз ҳар экран аз нав.
  Future<void> loadSummary() async {
    isPrivate = await _storage.getBool(SettingsKeys.privateAccount);
    limitsOn = await _storage.getBool(SettingsKeys.limits);
    closeFriends = (await _storage.getUsers(SettingsKeys.closeFriends)).length;
    blocked = (await _storage.getUsers(SettingsKeys.blocked)).length;
    favorites = (await _storage.getUsers(SettingsKeys.favorites)).length;
    muted = (await _storage.getUsers(SettingsKeys.muted)).length;
    update();
  }

  void search(String value) {
    query = value.trim().toLowerCase();
    update();
  }

  bool matches(String title) =>
      query.isEmpty || title.toLowerCase().contains(query);

  Future<bool> logout() => run(_service.logout);
}
