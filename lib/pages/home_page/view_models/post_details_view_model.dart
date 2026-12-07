import 'package:team3/pages/home_page/models/post_details_model.dart';
import 'package:team3/pages/home_page/services/post_details_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

class PostDetailsViewModel extends BaseViewModel {
  PostDetailsViewModel(this.postId, {PostDetailsService? service})
    : _service = service ?? PostDetailsService();

  final int postId;
  final PostDetailsService _service;

  PostDetailsModel? post;

  bool get isMine => post != null && post!.userId == TokenStorage.userId;

  Future<void> load() => run(() async {
    post = await _service.getPost(postId);
  });

  Future<bool> addComment(String text) async {
    if (text.trim().isEmpty) return false;
    final ok = await run(() => _service.addComment(postId, text.trim()));
    if (ok) await load();
    return ok;
  }

  Future<void> deleteComment(int commentId) async {
    if (await run(() => _service.deleteComment(commentId))) await load();
  }

  Future<bool> deletePost() => run(() => _service.deletePost(postId));

  // TODO(home_page): toggleLike, toggleFavorite.
}
