import 'package:team3/pages/settings/models/search_item_model.dart';
import 'package:team3/pages/settings/services/settings_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class RecentSearchesViewModel extends BaseViewModel {
  RecentSearchesViewModel({SettingsService? service})
    : _service = service ?? SettingsService();

  final SettingsService _service;

  List<SearchItemModel> items = [];

  Future<void> load() => run(() async {
    items = await _service.getSearches();
  });

  Future<bool> remove(SearchItemModel item) async {
    final ok = await run(() => _service.deleteSearch(item));
    if (ok) {
      items = items.where((i) => i != item).toList();
      update();
    }
    return ok;
  }

  Future<bool> clearAll() async {
    final ok = await run(_service.clearSearches);
    if (ok) {
      items = [];
      update();
    }
    return ok;
  }
}
