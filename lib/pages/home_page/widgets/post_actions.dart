import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';

/// ❤  💬  ✈ ............ 🔖
class PostActions extends StatelessWidget {
  const PostActions({
    super.key,
    required this.post,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
  });

  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
      child: Row(
        children: [
          IconButton(
            onPressed: onLike,
            icon: Icon(
              post.isLiked ? Icons.favorite : Icons.favorite_border,
              color: post.isLiked ? AppColors.like : AppColors.textPrimary,
              size: AppSizes.icon,
            ),
          ),
          IconButton(
            onPressed: onComment,
            icon: const Icon(
              Icons.chat_bubble_outline,
              size: AppSizes.icon - 2,
            ),
          ),
          IconButton(
            onPressed: onShare,
            icon: const Icon(Icons.send_outlined, size: AppSizes.icon - 2),
          ),
          const Spacer(),
          IconButton(
            onPressed: onSave,
            icon: Icon(
              post.isFavorite ? Icons.bookmark : Icons.bookmark_border,
              size: AppSizes.icon,
            ),
          ),
        ],
      ),
    );
  }
}
