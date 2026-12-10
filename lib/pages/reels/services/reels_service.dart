import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/models/share_target_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';

class ReelsService {
  final ApiClient _api = ApiClient.instance;

  /// GET /Post/get-reels
  Future<List<ReelModel>> getReels({int page = 1, int pageSize = 10}) async {
    final data = await _api.get(
      '/Post/get-reels',
      query: {'PageNumber': page, 'PageSize': pageSize},
    );
    return JsonReader.list(data).map(ReelModel.fromJson).toList();
  }

  /// POST /Post/add-post — form-data: Content + видео дар майдони `Images`.
  /// Пости видеоӣ дар /Post/get-reels ҳамчун reel меояд.
  Future<void> addReel({required ApiFile video, String? content}) =>
      _api.multipart(
        'POST',
        '/Post/add-post',
        fields: {'Content': content},
        files: [video],
      );

  // Фиристодани reel ба одамон дар чат. Қоидаи 6: методҳои худи reels.

  /// GET /Chat/get-chats — касоне, ки бо онҳо чат дорем.
  Future<List<ShareTargetModel>> getChatPartners() async {
    final data = await _api.get('/Chat/get-chats');
    final me = TokenStorage.userId;
    return JsonReader.list(data)
        .map((j) => ShareTargetModel.fromChatJson(j, me))
        .where((t) => t.userId.isNotEmpty && t.userId != me)
        .toList();
  }

  /// GET /User/get-users?UserName=
  Future<List<ShareTargetModel>> searchUsers(String userName) async {
    final data = await _api.get(
      '/User/get-users',
      query: {'UserName': userName, 'PageSize': 20},
    );
    final me = TokenStorage.userId;
    return JsonReader.list(data)
        .map(ShareTargetModel.fromUserJson)
        .where((t) => t.userId.isNotEmpty && t.userId != me)
        .toList();
  }

  /// POST /Chat/create-chat?receiverUserId= (агар чат бошад, ҳамонро медиҳад),
  /// баъд PUT /Chat/send-message (form-data: ChatId, MessageText).
  Future<void> sendToUser(String userId, String text) async {
    final data = await _api.post(
      '/Chat/create-chat',
      query: {'receiverUserId': userId},
    );
    final chatId = data is int ? data : int.tryParse('$data') ?? 0;
    await _api.multipart(
      'PUT',
      '/Chat/send-message',
      fields: {'ChatId': chatId, 'MessageText': text},
    );
  }

  /// POST /Post/like-post?postId=
  Future<void> like(int postId) =>
      _api.post('/Post/like-post', query: {'postId': postId});

  /// POST /Post/view-post?postId=
  Future<void> view(int postId) =>
      _api.post('/Post/view-post', query: {'postId': postId});

  /// POST /Post/add-comment — JSON { comment, postId }
  Future<void> addComment(int postId, String comment) => _api.post(
    '/Post/add-comment',
    body: {'comment': comment, 'postId': postId},
  );

  /// POST /Post/add-post-favorite — JSON { postId }
  Future<void> addFavorite(int postId) =>
      _api.post('/Post/add-post-favorite', body: {'postId': postId});

  // Тугмаи «Подписаться» дар reel. Қоидаи 6: ҳар саҳифа методи худро дорад.

  /// POST /FollowingRelationShip/add-following-relation-ship?followingUserId=
  Future<void> follow(String userId) => _successInErrors(
    () => _api.post(
      '/FollowingRelationShip/add-following-relation-ship',
      query: {'followingUserId': userId},
    ),
  );

  /// DELETE /FollowingRelationShip/delete-following-relation-ship?followingUserId=
  Future<void> unfollow(String userId) => _successInErrors(
    () => _api.delete(
      '/FollowingRelationShip/delete-following-relation-ship',
      query: {'followingUserId': userId},
    ),
  );

  /// Сервер ҳангоми follow/unfollow муваффақиятро дар `errors` мефиристад:
  /// `{"data": false, "errors": ["success followed"], "statusCode": 200}`.
  /// ApiClient инро хато меҳисобад — мо «success»-ро муваффақият мешуморем.
  Future<void> _successInErrors(Future<dynamic> Function() call) async {
    try {
      await call();
    } on ApiException catch (e) {
      if (!e.message.toLowerCase().contains('success')) rethrow;
    }
  }
}
