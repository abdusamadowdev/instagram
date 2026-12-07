import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Endpoint-ҳои Home (TEAM_GUIDE.md, қисми 5).
class HomeService {
  final ApiClient _api = ApiClient.instance;

  /// GET /Post/get-following-post — постҳои онҳое, ки ман follow кардаам.
  Future<List<PostModel>> getFollowingPosts({
    int page = 1,
    int pageSize = 10,
  }) async {
    final data = await _api.get(
      '/Post/get-following-post',
      query: {
        'UserId': TokenStorage.userId,
        'PageNumber': page,
        'PageSize': pageSize,
      },
    );
    return JsonReader.list(data).map(PostModel.fromJson).toList();
  }

  /// GET /Post/get-posts — ҳамаи постҳо. Вақте ман ҳанӯз касеро follow накардаам,
  /// лента холӣ намемонад: «Suggested posts» нишон медиҳем.
  Future<List<PostModel>> getSuggestedPosts({
    int page = 1,
    int pageSize = 10,
  }) async {
    final data = await _api.get(
      '/Post/get-posts',
      query: {'PageNumber': page, 'PageSize': pageSize},
    );
    return JsonReader.list(data).map(PostModel.fromJson).toList();
  }

  /// POST /Post/like-post — like / unlike (як endpoint барои ҳарду).
  Future<void> likePost(int postId) =>
      _api.post('/Post/like-post', query: {'postId': postId});

  /// POST /Post/add-post-favorite — ба «Saved» илова / хориҷ.
  Future<void> addFavorite(int postId) =>
      _api.post('/Post/add-post-favorite', body: {'postId': postId});

  /// POST /Post/view-post — вақте пост дида шуд.
  Future<void> viewPost(int postId) =>
      _api.post('/Post/view-post', query: {'postId': postId});
}
