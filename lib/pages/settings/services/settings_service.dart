import 'package:team3/pages/settings/models/account_model.dart';
import 'package:team3/pages/settings/models/search_item_model.dart';
import 'package:team3/pages/settings/models/settings_post_model.dart';
import 'package:team3/pages/settings/models/settings_user_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Ҳамаи endpoint-ҳое, ки экранҳои танзимот истифода мебаранд.
class SettingsService {
  final ApiClient _api = ApiClient.instance;

  // ---------- Аккаунт ----------

  /// GET /UserProfile/get-my-profile
  Future<AccountModel> getAccount() async => AccountModel.fromJson(
    JsonReader.map(await _api.get('/UserProfile/get-my-profile')),
  );

  /// PUT /Account/ChangePassword — ҳама дар query (на JSON!).
  Future<void> changePassword({
    required String oldPassword,
    required String password,
    required String confirmPassword,
  }) => _api.put(
    '/Account/ChangePassword',
    query: {
      'OldPassword': oldPassword,
      'Password': password,
      'ConfirmPassword': confirmPassword,
    },
  );

  /// DELETE /User/delete-user?userId= — аккаунти худамро нест мекунад!
  Future<void> deleteAccount() async {
    await _api.delete(
      '/User/delete-user',
      query: {'userId': TokenStorage.userId},
    );
    await TokenStorage.clear();
  }

  Future<void> logout() => TokenStorage.clear();

  // ---------- Контент ----------

  /// GET /UserProfile/get-post-favorites — «Сохраненное».
  Future<List<SettingsPostModel>> getSaved() async => JsonReader.list(
    await _api.get(
      '/UserProfile/get-post-favorites',
      query: {'PageNumber': 1, 'PageSize': 100},
    ),
  ).map(SettingsPostModel.fromPost).toList();

  /// GET /Post/get-my-posts — «Публикации» ва «Reels» дар «Ваши действия».
  Future<List<SettingsPostModel>> getMyPosts() async =>
      JsonReader.list(await _api.get('/Post/get-my-posts'))
          .map(SettingsPostModel.fromPost)
          .toList();

  /// DELETE /Post/delete-post?id=
  Future<void> deletePost(int id) =>
      _api.delete('/Post/delete-post', query: {'id': id});

  /// GET /Story/get-my-stories — «Архив историй».
  Future<List<SettingsPostModel>> getMyStories() async {
    final data = await _api.get('/Story/get-my-stories');
    final map = JsonReader.map(data);
    final list = map.containsKey('stories') ? map['stories'] : data;
    return JsonReader.list(list).map(SettingsPostModel.fromStory).toList();
  }

  /// DELETE /Story/DeleteStory?id=
  Future<void> deleteStory(int id) =>
      _api.delete('/Story/DeleteStory', query: {'id': id});

  // ---------- Недавние поисковые запросы ----------

  /// GET /User/get-search-histories + /User/get-user-search-histories
  Future<List<SearchItemModel>> getSearches() async {
    final users = JsonReader.list(
      await _api.get('/User/get-user-search-histories'),
    ).map(SearchItemModel.fromUser);
    final texts = JsonReader.list(await _api.get('/User/get-search-histories'))
        .map(SearchItemModel.fromText);
    return [...users, ...texts].where((s) => s.text.isNotEmpty).toList();
  }

  Future<void> deleteSearch(SearchItemModel item) => item.isUser
      ? _api.delete('/User/delete-user-search-history', query: {'id': item.id})
      : _api.delete('/User/delete-search-history', query: {'id': item.id});

  Future<void> clearSearches() async {
    await _api.delete('/User/delete-user-search-histories');
    await _api.delete('/User/delete-search-histories');
  }

  // ---------- Одамон (барои «Близкие друзья» ва ғ.) ----------

  /// Подписчики + подписки, бе такрор.
  Future<List<SettingsUserModel>> getPeople() async {
    final id = TokenStorage.userId;
    final following = JsonReader.list(
      await _api.get(
        '/FollowingRelationShip/get-subscriptions',
        query: {'UserId': id},
      ),
    ).map(SettingsUserModel.fromApi);
    final followers = JsonReader.list(
      await _api.get(
        '/FollowingRelationShip/get-subscribers',
        query: {'UserId': id},
      ),
    ).map(SettingsUserModel.fromApi);
    final byId = <String, SettingsUserModel>{};
    for (final u in [...following, ...followers]) {
      if (u.userId.isNotEmpty) byId.putIfAbsent(u.userId, () => u);
    }
    return byId.values.toList();
  }
}
