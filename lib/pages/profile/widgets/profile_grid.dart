import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/pages/profile/widgets/media_thumb.dart';

/// Grid-и 3 сутуна (катакҳои амудӣ 3:4), мисли профили Instagram.
class ProfileGrid extends StatelessWidget {
  const ProfileGrid({super.key, required this.posts, required this.onTap});

  final List<ProfilePostModel> posts;
  final ValueChanged<ProfilePostModel> onTap;

  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisSpacing: 1.5,
      crossAxisSpacing: 1.5,
      childAspectRatio: 3 / 4,
    ),
    itemCount: posts.length,
    itemBuilder: (context, i) =>
        ProfileGridCell(post: posts[i], onTap: () => onTap(posts[i])),
  );
}

class ProfileGridCell extends StatelessWidget {
  const ProfileGridCell({super.key, required this.post, required this.onTap});

  final ProfilePostModel post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: AppColors.inputFill,
          child: MediaThumb(file: post.image),
        ),
        if (post.isVideo || post.isCarousel)
          Positioned(
            top: AppSizes.s,
            right: AppSizes.s,
            child: Icon(
              post.isVideo
                  ? Icons.play_circle_outline
                  : Icons.collections_outlined,
              size: 20,
              color: AppColors.onDark,
              shadows: const [Shadow(color: AppColors.overlay, blurRadius: 4)],
            ),
          ),
      ],
    ),
  );
}

/// Ҳолати холии таб: иконаи даврадор + матн.
class ProfileEmptyTab extends StatelessWidget {
  const ProfileEmptyTab({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSizes.xxl, vertical: 56),
    child: Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.textPrimary, width: 2),
          ),
          child: Icon(icon, size: 32, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSizes.l),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.title.copyWith(fontSize: 20),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSizes.s),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: AppTextStyles.secondary,
          ),
        ],
      ],
    ),
  );
}
