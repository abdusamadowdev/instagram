import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Сари пост: avatar · username (зераш title) · «⋯».
class PostHeader extends StatelessWidget {
  const PostHeader({
    super.key,
    required this.post,
    this.onUserTap,
    this.onMore,
  });

  final PostModel post;
  final VoidCallback? onUserTap;

  /// «⋯». Агар null бошад — тугма хира, вале ҷояш мемонад (мисли Instagram).
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          const SizedBox(width: AppSizes.m),
          GestureDetector(
            onTap: onUserTap,
            child: AvatarView(
              image: post.userImage,
              size: AppSizes.avatarSmall,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: onUserTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.userName,
                    style: AppTextStyles.username,
                    maxLines: 1,
                  ),
                  if (post.title.isNotEmpty)
                    Text(post.title, style: AppTextStyles.small, maxLines: 1),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onMore ?? () {},
            icon: const Icon(AppIcons.more, size: 22),
          ),
          const SizedBox(width: AppSizes.xs),
        ],
      ),
    );
  }
}
