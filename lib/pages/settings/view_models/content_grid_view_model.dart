import 'package:team3/pages/settings/models/settings_post_model.dart';
import 'package:team3/pages/settings/services/settings_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// Кадом grid: «Сохраненное», «Публикации», «Reels» ё «Архив историй».
enum ContentSource { saved, posts, reels, stories }

/// Grid бо режими «Выбрать» → «Удалить».
class ContentGridViewModel extends BaseViewModel {
  ContentGridViewModel(this.source, {SettingsService? service})
    : _service = service ?? SettingsService();

  final ContentSource source;
  final SettingsService _service;

  List<SettingsPostModel> items = [];
  bool selecting = false;
  final Set<int> selected = {};

  /// «Сохраненное»-ро аз ин ҷо нест карда намешавад (сервер endpoint надорад).
  bool get canDelete => source != ContentSource.saved;

  Future<void> load() => run(() async {
    items = switch (source) {
      ContentSource.saved => await _service.getSaved(),
      ContentSource.posts => await _service.getMyPosts(),
      ContentSource.reels =>
        (await _service.getMyPosts()).where((p) => p.isVideo).toList(),
      ContentSource.stories => await _service.getMyStories(),
    };
  });

  void toggleSelecting() {
    selecting = !selecting;
    selected.clear();
    update();
  }

  void toggle(SettingsPostModel item) {
    selected.contains(item.id)
        ? selected.remove(item.id)
        : selected.add(item.id);
    update();
  }

  Future<bool> deleteSelected() async {
    final ids = selected.toList();
    final ok = await run(() async {
      for (final id in ids) {
        source == ContentSource.stories
            ? await _service.deleteStory(id)
            : await _service.deletePost(id);
      }
    });
    if (ok) {
      items = items.where((i) => !ids.contains(i.id)).toList();
      selected.clear();
      selecting = false;
      update();
    }
    return ok;
  }
}
