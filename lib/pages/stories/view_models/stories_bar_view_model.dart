import 'package:team3/pages/stories/models/story_user_model.dart';
import 'package:team3/pages/stories/services/story_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class StoriesBarViewModel extends BaseViewModel {
  StoriesBarViewModel({StoryService? service})
    : _service = service ?? StoryService();

  final StoryService _service;

  List<StoryUserModel> users = [];

  Future<void> load() => run(() async {
    users = await _service.getStories();
  });

  // TODO(stories): «Your story» — getMyStories, addStory бо image_picker.
}
