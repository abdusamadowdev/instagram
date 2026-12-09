import 'package:team3/pages/settings/models/settings_user_model.dart';
import 'package:team3/pages/settings/services/settings_service.dart';
import 'package:team3/pages/settings/services/settings_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// «Близкие друзья», «Избранное», «Скрытые», «Заблокированные».
/// Одамон аз сервер (подписчики + подписки), интихоб — дар телефон.
class UserPickViewModel extends BaseViewModel {
  UserPickViewModel(
    this.storageKey, {
    SettingsService? service,
    SettingsStorage? storage,
  }) : _service = service ?? SettingsService(),
       _storage = storage ?? SettingsStorage();

  final String storageKey;
  final SettingsService _service;
  final SettingsStorage _storage;

  List<SettingsUserModel> people = [];
  List<SettingsUserModel> selected = [];
  String query = '';

  Set<String> get selectedIds => selected.map((u) => u.userId).toSet();

  /// Танҳо рӯйхати интихобшуда (барои «Заблокированные» — бе сервер).
  Future<void> loadSelected() async {
    selected = await _storage.getUsers(storageKey);
    update();
  }

  Future<void> load() async {
    await loadSelected();
    await run(() async {
      people = await _service.getPeople();
    });
  }

  void search(String value) {
    query = value.trim().toLowerCase();
    update();
  }

  List<SettingsUserModel> filter(List<SettingsUserModel> list) => query.isEmpty
      ? list
      : list
            .where(
              (u) =>
                  u.userName.toLowerCase().contains(query) ||
                  u.fullName.toLowerCase().contains(query),
            )
            .toList();

  /// Тавсияҳо — касоне, ки ҳанӯз интихоб нашудаанд.
  List<SettingsUserModel> get suggestions {
    final ids = selectedIds;
    return filter(people.where((u) => !ids.contains(u.userId)).toList());
  }

  bool isSelected(SettingsUserModel user) => selectedIds.contains(user.userId);

  Future<void> toggle(SettingsUserModel user) async {
    if (isSelected(user)) {
      selected = selected.where((u) => u.userId != user.userId).toList();
    } else {
      selected = [...selected, user];
    }
    update();
    await _storage.setUsers(storageKey, selected);
  }

  Future<void> clear() async {
    selected = [];
    update();
    await _storage.setUsers(storageKey, selected);
  }
}
