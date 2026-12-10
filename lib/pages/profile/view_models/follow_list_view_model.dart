import 'package:team3/pages/profile/models/follow_user_model.dart';
import 'package:team3/pages/profile/services/profile_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Рӯйхатҳои «подписчики» ва «подписки» + ҷустуҷӯ + тугмаи follow.
class FollowListViewModel extends BaseViewModel {
  FollowListViewModel(this.userId, {ProfileService? service})
    : _service = service ?? ProfileService();

  final String userId;
  final ProfileService _service;

  List<FollowUserModel> followers = [];
  List<FollowUserModel> following = [];

  /// Касоне, ки МАН ба онҳо обуна ҳастам — барои тугмаи «Подписаться / Подписки».
  final Set<String> myFollowingIds = {};
  final Set<String> _busy = {};
  String query = '';

  String get myId => TokenStorage.userId;

  Future<void> load() => run(() async {
    followers = await _service.getSubscribers(userId);
    following = await _service.getSubscriptions(userId);
    final mine = userId == myId
        ? following
        : await _service.getSubscriptions(myId);
    myFollowingIds
      ..clear()
      ..addAll(mine.map((u) => u.userId));
  });

  void search(String value) {
    query = value.trim().toLowerCase();
    update();
  }

  List<FollowUserModel> filter(List<FollowUserModel> list) => query.isEmpty
      ? list
      : list
            .where(
              (u) =>
                  u.userName.toLowerCase().contains(query) ||
                  u.fullName.toLowerCase().contains(query),
            )
            .toList();

  bool isFollowing(FollowUserModel user) =>
      myFollowingIds.contains(user.userId);

  bool isBusy(FollowUserModel user) => _busy.contains(user.userId);

  Future<bool> toggleFollow(FollowUserModel user) async {
    if (_busy.contains(user.userId)) return false;
    final wasFollowing = isFollowing(user);
    _busy.add(user.userId);
    final ok = await run(
      () => wasFollowing
          ? _service.unfollow(user.userId)
          : _service.follow(user.userId),
    );
    _busy.remove(user.userId);
    if (ok) {
      wasFollowing
          ? myFollowingIds.remove(user.userId)
          : myFollowingIds.add(user.userId);
    }
    update();
    return ok;
  }
}
