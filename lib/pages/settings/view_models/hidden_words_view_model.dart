import 'package:team3/pages/settings/models/settings_config.dart';
import 'package:team3/pages/settings/services/settings_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// «Скрытые слова»: калимаҳо бо вергул илова мешаванд.
class HiddenWordsViewModel extends BaseViewModel {
  HiddenWordsViewModel({SettingsStorage? storage})
    : _storage = storage ?? SettingsStorage();

  final SettingsStorage _storage;

  List<String> words = [];

  Future<void> load() async {
    words = await _storage.getList(SettingsKeys.hiddenWords);
    update();
  }

  Future<void> add(String text) async {
    final fresh = text
        .split(',')
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.isNotEmpty && !words.contains(w));
    words = [...words, ...fresh.toSet()];
    update();
    await _storage.setList(SettingsKeys.hiddenWords, words);
  }

  Future<void> remove(String word) async {
    words = words.where((w) => w != word).toList();
    update();
    await _storage.setList(SettingsKeys.hiddenWords, words);
  }
}
