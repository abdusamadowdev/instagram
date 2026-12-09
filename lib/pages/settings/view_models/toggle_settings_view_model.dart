import 'package:team3/pages/settings/models/settings_option_model.dart';
import 'package:team3/pages/settings/services/settings_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// Экранҳои on/off ва интихоб — ҳама дар телефон нигоҳ дошта мешаванд.
class ToggleSettingsViewModel extends BaseViewModel {
  ToggleSettingsViewModel({SettingsStorage? storage})
    : _storage = storage ?? SettingsStorage();

  final SettingsStorage _storage;

  final Map<String, bool> values = {};
  String? choice;
  bool ready = false;

  Future<void> loadToggles(ToggleConfig config) async {
    for (final section in config.sections) {
      for (final o in section.options) {
        values[o.key] = await _storage.getBool(o.key, fallback: o.defaultValue);
      }
    }
    ready = true;
    update();
  }

  Future<void> loadChoice(ChoiceConfig config) async {
    choice = await _storage.getString(config.key) ?? config.defaultValue;
    ready = true;
    update();
  }

  bool valueOf(ToggleOption o) => values[o.key] ?? o.defaultValue;

  Future<void> toggle(ToggleOption o, bool value) async {
    values[o.key] = value;
    update();
    await _storage.setBool(o.key, value);
  }

  Future<void> choose(ChoiceConfig config, String value) async {
    choice = value;
    update();
    await _storage.setString(config.key, value);
  }
}
