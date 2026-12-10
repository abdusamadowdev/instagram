import 'package:flutter/material.dart';
import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/widgets/format_count.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/media_view.dart';

/// Фосилаи байни катакҳо (мисли Instagram, хеле борик).
const double exploreGap = 2;

/// Панҷ катак: гурӯҳи 2×2 ва як катаки баланд (ду қатор).
/// Катаки баланд як блок дар рост, блоки дигар дар чап — мисли Explore-и Instagram.
class ExploreMosaicBlock extends StatelessWidget {
  const ExploreMosaicBlock({
    super.key,
    required this.posts,
    required this.tileSize,
    required this.tallOnRight,
    required this.onTap,
  });

  final List<ExplorePostModel> posts;
  final double tileSize;
  final bool tallOnRight;
  final ValueChanged<ExplorePostModel> onTap;

  @override
  Widget build(BuildContext context) {
    final s = tileSize;
    Widget square(ExplorePostModel p) => SizedBox.square(
      dimension: s,
      child: ExploreTile(post: p, onTap: onTap),
    );

    // Охири рӯйхат (камтар аз 5): қатори оддии квадратҳо.
    if (posts.length < 5) {
      return Wrap(
        spacing: exploreGap,
        runSpacing: exploreGap,
        children: [for (final p in posts) square(p)],
      );
    }

    // Ҷойи баланд ба видеои аввал дода мешавад, мисли Instagram.
    final videoIndex = posts.indexWhere((p) => p.isVideo);
    final tall = posts[videoIndex < 0 ? 0 : videoIndex];
    final small = [...posts]..remove(tall);

    final grid = Column(
      children: [
        Row(
          children: [
            square(small[0]),
            const SizedBox(width: exploreGap),
            square(small[1]),
          ],
        ),
        const SizedBox(height: exploreGap),
        Row(
          children: [
            square(small[2]),
            const SizedBox(width: exploreGap),
            square(small[3]),
          ],
        ),
      ],
    );
    final tallTile = SizedBox(
      width: s,
      height: s * 2 + exploreGap,
      child: ExploreTile(post: tall, onTap: onTap),
    );

    return Row(
      children: tallOnRight
          ? [grid, const SizedBox(width: exploreGap), tallTile]
          : [tallTile, const SizedBox(width: exploreGap), grid],
    );
  }
}

/// Як катак: расм ё кадри аввали видео, бо нишонаҳои Instagram.
class ExploreTile extends StatelessWidget {
  const ExploreTile({super.key, required this.post, required this.onTap});

  final ExplorePostModel post;
  final ValueChanged<ExplorePostModel> onTap;

  static const List<Shadow> _shadow = [
    Shadow(color: AppColors.overlay, blurRadius: 4),
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(post),
      child: ColoredBox(
        color: AppColors.inputFill,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Видео: танҳо кадри аввал, бе овоз ва бе бозӣ.
            IgnorePointer(
              child: MediaView(
                file: post.image,
                autoPlay: false,
                interactive: false,
              ),
            ),
            if (post.isVideo)
              const Positioned(
                top: AppSizes.s,
                right: AppSizes.s,
                child: Icon(
                  Icons.movie_outlined,
                  color: AppColors.onDark,
                  size: 20,
                  shadows: _shadow,
                ),
              )
            else if (post.imageCount > 1)
              const Positioned(
                top: AppSizes.s,
                right: AppSizes.s,
                child: Icon(
                  Icons.collections_outlined,
                  color: AppColors.onDark,
                  size: 18,
                  shadows: _shadow,
                ),
              ),
            if (post.isVideo && post.viewCount > 0)
              Positioned(
                left: AppSizes.s,
                bottom: AppSizes.s,
                child: Row(
                  children: [
                    const Icon(
                      Icons.play_arrow_outlined,
                      color: AppColors.onDark,
                      size: 16,
                      shadows: _shadow,
                    ),
                    Text(
                      formatCount(post.viewCount),
                      style: AppTextStyles.onDark.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        shadows: _shadow,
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
