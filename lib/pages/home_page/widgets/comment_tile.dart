import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Як шарҳ: avatar, «username матн», вақт. Пахш карда нигоҳ доштан — нест кардан.
class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    this.onDelete,
    this.onUserTap,
  });

  final CommentModel comment;
  final VoidCallback? onDelete;
  final VoidCallback? onUserTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onLongPress: onDelete,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.l,
          vertical: AppSizes.s,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onUserTap,
              child: AvatarView(
                image: comment.userImage,
                size: AppSizes.avatarSmall,
              ),
            ),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${comment.userName} ',
                          style: AppTextStyles.username,
                        ),
                        TextSpan(text: comment.text, style: AppTextStyles.body),
                      ],
                    ),
                  ),
                  if (comment.createdAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSizes.xs),
                      child: Text(
                        timeAgo(comment.createdAt),
                        style: AppTextStyles.caption,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
