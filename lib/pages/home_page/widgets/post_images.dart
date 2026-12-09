import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/media_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Расмҳои пост: агар якчанд бошад — варақ задан, «2/5» ва нуқтаҳо.
/// Double-tap — дили калон ва like.
class PostImages extends StatefulWidget {
  const PostImages({
    super.key,
    required this.images,
    required this.onDoubleTap,
  });

  final List<String> images;
  final VoidCallback onDoubleTap;

  @override
  State<PostImages> createState() => _PostImagesState();
}

class _PostImagesState extends State<PostImages>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  late final AnimationController _heart = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    widget.onDoubleTap();
    _heart.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final many = images.length > 1;

    return Column(
      children: [
        GestureDetector(
          onDoubleTap: _onDoubleTap,
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (images.isEmpty)
                  const NetworkImageView(image: null)
                else
                  PageView.builder(
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) => MediaView(file: images[i]),
                  ),
                if (many)
                  Positioned(
                    top: AppSizes.m,
                    right: AppSizes.m,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s,
                        vertical: AppSizes.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.overlay,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusLarge,
                        ),
                      ),
                      child: Text(
                        '${_index + 1}/${images.length}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.onDark,
                        ),
                      ),
                    ),
                  ),
                Center(child: _BigHeart(animation: _heart)),
              ],
            ),
          ),
        ),
        if (many)
          Padding(
            padding: const EdgeInsets.only(top: AppSizes.s),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < images.length; i++)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _index
                          ? AppColors.primary
                          : AppColors.divider,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Дили сафеди калон, ки пас аз double-tap калон шуда, нопадид мешавад.
class _BigHeart extends StatelessWidget {
  const _BigHeart({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        if (t == 0 || t == 1) return const SizedBox.shrink();
        final scale = t < 0.3 ? t / 0.3 * 1.2 : 1.2 - (t - 0.3) * 0.3;
        final opacity = t < 0.7 ? 1.0 : (1 - t) / 0.3;
        return Opacity(
          opacity: opacity.clamp(0, 1),
          child: Transform.scale(
            scale: scale,
            child: const Icon(
              Icons.favorite,
              color: AppColors.onDark,
              size: 100,
            ),
          ),
        );
      },
    );
  }
}
