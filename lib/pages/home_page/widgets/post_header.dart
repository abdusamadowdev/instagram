import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Avatar + username + «⋯» дар болои пост.
class PostHeader extends StatelessWidget {
  const PostHeader({super.key, required this.post, this.onUserTap});

  final PostModel post;
  final VoidCallback? onUserTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.m,
        AppSizes.s,
        AppSizes.xs,
        AppSizes.s,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onUserTap,
            child: AvatarView(
              image: post.userImage,
              size: AppSizes.avatarSmall,
            ),
          ),
          const SizedBox(width: AppSizes.s + 2),
          Expanded(
            child: GestureDetector(
              onTap: onUserTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.userName, style: AppTextStyles.username),
                  if (post.title.isNotEmpty)
                    Text(post.title, style: AppTextStyles.caption, maxLines: 1),
                ],
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
        ],
      ),
    );
  }
}
