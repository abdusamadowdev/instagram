import 'package:team3/pages/home_page/models/post_details_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';

class PostDetailsService {
  final ApiClient _api = ApiClient.instance;

  /// GET /Post/get-post-by-id?id=
  Future<PostDetailsModel> getPost(int id) async {
    final data = await _api.get('/Post/get-post-by-id', query: {'id': id});
    return PostDetailsModel.fromJson(JsonReader.map(data));
  }

  /// POST /Post/add-comment — JSON: { "comment": "...", "postId": 1 }
  Future<void> addComment(int postId, String comment) => _api.post(
    '/Post/add-comment',
    body: {'comment': comment, 'postId': postId},
  );

  /// DELETE /Post/delete-comment?commentId=
  Future<void> deleteComment(int commentId) =>
      _api.delete('/Post/delete-comment', query: {'commentId': commentId});

  /// POST /Post/like-post?postId=
  Future<void> likePost(int postId) =>
      _api.post('/Post/like-post', query: {'postId': postId});

  /// POST /Post/add-post-favorite — JSON: { "postId": 1 }
  Future<void> addFavorite(int postId) =>
      _api.post('/Post/add-post-favorite', body: {'postId': postId});

  /// DELETE /Post/delete-post?id= — танҳо барои пости худам.
  Future<void> deletePost(int id) =>
      _api.delete('/Post/delete-post', query: {'id': id});
}
