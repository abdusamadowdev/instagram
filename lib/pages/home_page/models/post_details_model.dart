import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Ҷавоби `/Post/get-post-by-id`. Ин модел аз PostModel-и Home ҷудо аст — қасдан.
class PostDetailsModel {
  PostDetailsModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.title,
    required this.content,
    required this.images,
    required this.likeCount,
    required this.isLiked,
    required this.comments,
  });

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String title;
  final String content;
  final List<String> images;
  int likeCount;
  bool isLiked;
  final List<CommentModel> comments;

  factory PostDetailsModel.fromJson(Map<String, dynamic> json) =>
      PostDetailsModel(
        id: JsonReader.integer(json, const ['postId', 'id']),
        userId: JsonReader.string(json, const ['userId']),
        userName: JsonReader.string(json, const ['userName']),
        userImage: JsonReader.string(json, const ['userImage', 'userAvatar']),
        title: JsonReader.string(json, const ['title']),
        content: JsonReader.string(json, const ['content']),
        images: JsonReader.strings(json, const ['images', 'files']),
        likeCount: JsonReader.integer(json, const [
          'postLikeCount',
          'likeCount',
        ]),
        isLiked: JsonReader.boolean(json, const ['postLike', 'isLiked']),
        comments: JsonReader.list(json['comments'])
            .map(CommentModel.fromJson)
            .toList(),
      );
}
