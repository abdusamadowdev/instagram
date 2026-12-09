import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/pages/stories/models/story_user_model.dart';
import 'package:team3/pages/stories/services/story_service.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

class StoriesBarViewModel extends BaseViewModel {
  StoriesBarViewModel({StoryService? service})
    : _service = service ?? StoryService();

  final StoryService _service;

  /// Stories-и дигарон (бе ман).
  List<StoryUserModel> users = [];
  List<StoryModel> myStories = [];
  bool isUploading = false;

  /// Корбароне, ки дар ҳамин сессия дида шуданд — ҳалқаашон хокистарӣ мешавад.
  final Set<String> _seen = {};

  String get myUserId => TokenStorage.userId;
  bool get hasMyStory => myStories.isNotEmpty;
  String get myAvatar => myStories.isEmpty ? '' : myStories.first.userAvatar;

  bool isSeen(StoryUserModel user) => _seen.contains(user.userId);

  Future<void> load() => run(() async {
    final results = await Future.wait([
      _service.getStories(),
      _service.getMyStories().catchError((_) => <StoryModel>[]),
    ]);
    final all = results[0] as List<StoryUserModel>;
    myStories = results[1] as List<StoryModel>;
    users = all.where((u) => u.userId != myUserId).toList()
      // Дидашудаҳо ба охир.
      ..sort((a, b) => (isSeen(a) ? 1 : 0).compareTo(isSeen(b) ? 1 : 0));
  });

  void markSeen(String userId) {
    if (_seen.add(userId)) {
      users.sort((a, b) => (isSeen(a) ? 1 : 0).compareTo(isSeen(b) ? 1 : 0));
      update();
    }
  }

  /// POST /Story/AddStories. `true` — бор шуд.
  Future<bool> addStory(ApiFile image) async {
    isUploading = true;
    update();
    try {
      await _service.addStory(image);
      myStories = await _service.getMyStories();
      return true;
    } catch (_) {
      return false;
    } finally {
      isUploading = false;
      update();
    }
  }
}
