import 'package:flutter/material.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/view_models/reels_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/share_sheet.dart';
import 'package:team3/shared/widgets/state_view.dart';
import 'package:team3/shared/widgets/video_view.dart';

/// Reels: видеоҳо дар тамоми экран, бо ангушт боло/поён.
class ReelsView extends StatelessWidget {
  const ReelsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ReelsViewModel>(
      create: ReelsViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.dark,
        body: StateView(
          viewModel: vm,
          isEmpty: vm.reels.isEmpty,
          onRetry: vm.load,
          child: PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: vm.reels.length,
            onPageChanged: vm.onPageChanged,
            itemBuilder: (context, i) => _ReelPage(
              reel: vm.reels[i],
              onLike: () => vm.toggleLike(vm.reels[i]),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReelPage extends StatelessWidget {
  const _ReelPage({required this.reel, required this.onLike});

  final ReelModel reel;
  final VoidCallback onLike;

  /// Сервер номро ба GUID иваз мекунад (баъзан бе `.mp4`), бинобар ин
  /// дар reels ҳар файл видео ҳисоб мешавад, магар аниқ сурат бошад.
  bool get _isImage {
    final f = reel.video.toLowerCase().split('?').first;
    return const [
      '.jpg',
      '.jpeg',
      '.png',
      '.gif',
      '.webp',
      '.bmp',
    ].any(f.endsWith);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (reel.video.isEmpty)
          const Center(
            child: Icon(Icons.videocam_off_outlined, color: AppColors.onDark),
          )
        else if (_isImage)
          NetworkImageView(image: reel.video, fit: BoxFit.contain)
        else
          VideoView(
            key: ValueKey(reel.video),
            file: reel.video,
            fit: BoxFit.cover,
            muted: false,
          ),
        // Сояи поён, то матн хонда шавад.
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.transparent,
                  AppColors.dark.withValues(alpha: 0.54),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: AppSizes.l,
          right: 72,
          bottom: AppSizes.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  AvatarView(image: reel.userImage, size: 32),
                  const SizedBox(width: AppSizes.s),
                  Flexible(
                    child: Text(
                      reel.userName,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.onDark.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (reel.content.isNotEmpty) ...[
                const SizedBox(height: AppSizes.s),
                Text(
                  reel.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.onDark,
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: AppSizes.s,
          bottom: AppSizes.xl + 48,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  reel.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: reel.isLiked ? AppColors.like : AppColors.onDark,
                  size: 30,
                ),
                onPressed: onLike,
              ),
              Text('${reel.likeCount}', style: AppTextStyles.onDark),
              const SizedBox(height: AppSizes.m),
              const Icon(
                Icons.mode_comment_outlined,
                color: AppColors.onDark,
                size: 28,
              ),
              const SizedBox(height: AppSizes.xs),
              Text('${reel.commentCount}', style: AppTextStyles.onDark),
              const SizedBox(height: AppSizes.s),
              // ➤ ФИРИСТОДАН ба чат
              IconButton(
                icon: Transform.rotate(
                  angle: -0.5,
                  child: const Icon(
                    Icons.send_outlined,
                    color: AppColors.onDark,
                    size: 28,
                  ),
                ),
                onPressed: () =>
                    showShareSheet(context, postId: reel.id, reel: true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
