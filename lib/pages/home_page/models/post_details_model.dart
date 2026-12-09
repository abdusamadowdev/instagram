import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Ҷавоби `/Post/get-post-by-id`: худи пост (ҳамон [PostModel]-и лента) + шарҳҳо.
class PostDetailsModel {
  PostDetailsModel({required this.post, required this.comments});

  final PostModel post;
  final List<CommentModel> comments;

  factory PostDetailsModel.fromJson(Map<String, dynamic> json) =>
      PostDetailsModel(
        post: PostModel.fromJson(json),
        comments: JsonReader.list(json['comments'])
            .map(CommentModel.fromJson)
            .toList(),
      );
}
