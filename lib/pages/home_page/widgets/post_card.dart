import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/widgets/post_actions.dart';
import 'package:team3/pages/home_page/widgets/post_header.dart';
import 'package:team3/pages/home_page/widgets/post_images.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';

/// Як пост дар лента. Худаш ҳеҷ чизро намедонад — ҳама амалҳо аз ViewModel меоянд.
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onDoubleTapLike,
    required this.onSave,
    required this.onOpenComments,
    required this.onOpenUser,
    required this.onShare,
  });

  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onDoubleTapLike;
  final VoidCallback onSave;
  final VoidCallback onOpenComments;
  final VoidCallback onOpenUser;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: AppSizes.m + 2);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostHeader(post: post, onUserTap: onOpenUser),
          PostImages(images: post.images, onDoubleTap: onDoubleTapLike),
          PostActions(
            post: post,
            onLike: onLike,
            onComment: onOpenComments,
            onShare: onShare,
            onSave: onSave,
          ),
          if (post.likeCount > 0)
            Padding(
              padding: side,
              child: Text(
                post.likeCount == 1 ? '1 like' : '${post.likeCount} likes',
                style: AppTextStyles.username,
              ),
            ),
          if (post.content.isNotEmpty)
            Padding(
              padding: side.copyWith(top: AppSizes.xs),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${post.userName} ',
                      style: AppTextStyles.username,
                    ),
                    TextSpan(text: post.content, style: AppTextStyles.body),
                  ],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (post.commentCount > 0)
            Padding(
              padding: side.copyWith(top: AppSizes.xs),
              child: GestureDetector(
                onTap: onOpenComments,
                child: Text(
                  post.commentCount == 1
                      ? 'View 1 comment'
                      : 'View all ${post.commentCount} comments',
                  style: AppTextStyles.secondary,
                ),
              ),
            ),
          if (post.createdAt != null)
            Padding(
              padding: side.copyWith(top: AppSizes.xs),
              child: Text(
                timeAgo(post.createdAt),
                style: AppTextStyles.caption,
              ),
            ),
        ],
      ),
    );
  }
}
