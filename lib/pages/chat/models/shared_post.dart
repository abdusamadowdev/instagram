// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ПОСТ/REEL-И ФИРИСТОДАШУДА — маълумот барои корт ва саҳифаи пурра.
// SharedPost.load(id) — бо кэш (чат ҳар 5 сония нав мешавад).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/helpers/json_reader.dart';

class SharedPost {
  SharedPost({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.content,
    required this.files,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
    required this.isFavorite,
    required this.createdAt,
  });

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String content;
  final List<String> files;
  int likeCount;
  final int commentCount;
  bool isLiked;
  bool isFavorite;
  final DateTime? createdAt;

  String get firstFile => files.isEmpty ? '' : files.first;

  static final Map<int, Future<SharedPost?>> _cache = {};

  // ▶ ГИРИФТАН (бо кэш). [fresh] — аз нав аз сервер.
  static Future<SharedPost?> load(int id, {bool fresh = false}) {
    if (fresh) _cache.remove(id);
    return _cache.putIfAbsent(id, () async {
      try {
        final data = await ApiClient.instance.get(
          '/Post/get-post-by-id',
          query: {'id': id},
        );
        final j = JsonReader.map(data);
        return SharedPost(
          id: id,
          userId: JsonReader.string(j, const ['userId']),
          userName: JsonReader.string(j, const ['userName']),
          userImage: JsonReader.string(j, const [
            'userImage',
            'userAvatar',
            'image',
          ]),
          content: JsonReader.string(j, const ['content', 'title']),
          files: JsonReader.strings(j, const ['images', 'files']),
          likeCount: JsonReader.integer(j, const [
            'postLikeCount',
            'likeCount',
          ]),
          commentCount: JsonReader.integer(j, const [
            'commentCount',
            'comments',
          ]),
          isLiked: JsonReader.boolean(j, const ['postLike', 'isLiked']),
          isFavorite: JsonReader.boolean(j, const [
            'postFavorite',
            'isFavorite',
          ]),
          createdAt: JsonReader.date(j, const [
            'datePublished',
            'createdAt',
            'createAt',
          ])?.toLocal(),
        );
      } on ApiException {
        _cache.remove(id); // дафъаи дигар боз кӯшиш
        return null;
      }
    });
  }

  // ▶ ЛАЙК / ЗАХИРА.
  Future<void> toggleLike() async {
    isLiked = !isLiked;
    likeCount += isLiked ? 1 : -1;
    try {
      await ApiClient.instance.post('/Post/like-post', query: {'postId': id});
    } on ApiException {
      isLiked = !isLiked;
      likeCount += isLiked ? 1 : -1;
    }
  }

  Future<void> toggleFavorite() async {
    isFavorite = !isFavorite;
    try {
      await ApiClient.instance.post(
        '/Post/add-post-favorite',
        body: {'postId': id},
      );
    } on ApiException {
      isFavorite = !isFavorite;
    }
  }

  /// Ҷавоб аз саҳифаи пост → паём дар ҳамон чат.
  static Future<bool> reply(int chatId, String text) async {
    try {
      await ApiClient.instance.multipart(
        'PUT',
        '/Chat/send-message',
        fields: {'ChatId': chatId, 'MessageText': text},
      );
      return true;
    } on ApiException {
      return false;
    }
  }
}
