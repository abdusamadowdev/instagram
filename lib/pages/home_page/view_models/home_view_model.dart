import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/services/home_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class HomeViewModel extends BaseViewModel {
  HomeViewModel({HomeService? service}) : _service = service ?? HomeService();

  final HomeService _service;

  List<PostModel> posts = [];

  Future<void> load() => run(() async {
    posts = await _service.getFollowingPosts();
  });

  /// Аввал экранро иваз мекунем, баъд ба сервер мефиристем (optimistic update).
  Future<void> toggleLike(PostModel post) async {
    post.isLiked = !post.isLiked;
    post.likeCount += post.isLiked ? 1 : -1;
    update();
    try {
      await _service.likePost(post.id);
    } catch (_) {
      post.isLiked = !post.isLiked;
      post.likeCount += post.isLiked ? 1 : -1;
      update();
    }
  }

  // TODO(home_page): toggleFavorite, loadMore (саҳифабандӣ), viewPost.
}
