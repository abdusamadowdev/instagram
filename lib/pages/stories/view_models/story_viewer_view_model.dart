import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/pages/stories/services/story_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class StoryViewerViewModel extends BaseViewModel {
  StoryViewerViewModel(this.userId, {StoryService? service})
    : _service = service ?? StoryService();

  final String userId;
  final StoryService _service;

  List<StoryModel> stories = [];
  int index = 0;

  StoryModel? get current => stories.isEmpty ? null : stories[index];

  Future<void> load() => run(() async {
    stories = await _service.getUserStories(userId);
    _markViewed();
  });

  /// `false` — агар stories тамом шуд (View экранро мепӯшад).
  bool next() {
    if (index >= stories.length - 1) return false;
    index++;
    _markViewed();
    update();
    return true;
  }

  void previous() {
    if (index == 0) return;
    index--;
    update();
  }

  Future<void> like() async {
    final story = current;
    if (story != null) await _service.likeStory(story.id);
  }

  void _markViewed() {
    final story = current;
    if (story != null) _service.addView(story.id).ignore();
  }

  // TODO(stories): таймери 5 сония ва progress bar.
}
