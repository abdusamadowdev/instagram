import 'package:flutter/material.dart';
import 'package:team3/pages/stories/view_models/story_viewer_view_model.dart';
import 'package:team3/pages/stories/widgets/story_progress_bars.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/error_view.dart';
import 'package:team3/shared/widgets/loading_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Экрани пурраи story. Аргумент: `userId` (String).
/// Бо `pop(true)` мепӯшад, агар story-и худам нест шуда бошад.
class StoryViewerView extends StatelessWidget {
  const StoryViewerView({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<StoryViewerViewModel>(
      create: () => StoryViewerViewModel(userId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final Widget body;
        if (vm.current != null) {
          body = _StoryPlayer(vm: vm);
        } else if (vm.isLoading) {
          body = const LoadingView();
        } else {
          body = ErrorView(
            message: vm.error ?? 'Story нест',
            onRetry: vm.error != null ? vm.load : null,
          );
        }
        return Scaffold(
          backgroundColor: AppColors.dark,
          body: SafeArea(child: body),
        );
      },
    );
  }
}

/// Таймер ва идоракунӣ: зарба ба чап/рост, пахш карда нигоҳ доштан — таваққуф,
/// ба поён кашидан — пӯшидан.
class _StoryPlayer extends StatefulWidget {
  const _StoryPlayer({required this.vm});

  final StoryViewerViewModel vm;

  @override
  State<_StoryPlayer> createState() => _StoryPlayerState();
}

class _StoryPlayerState extends State<_StoryPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _timer = AnimationController(
    vsync: this,
    duration: StoryViewerViewModel.storyDuration,
  )..addStatusListener(_onTimer);

  bool _deleted = false;

  StoryViewerViewModel get vm => widget.vm;

  @override
  void initState() {
    super.initState();
    _timer.forward();
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  void _onTimer(AnimationStatus status) {
    if (status == AnimationStatus.completed) _next();
  }

  void _next() {
    if (vm.next()) {
      _timer.forward(from: 0);
    } else {
      _close();
    }
  }

  void _previous() {
    vm.previous();
    _timer.forward(from: 0);
  }

  void _close() {
    if (mounted) Navigator.pop(context, _deleted);
  }

  void _pause() => _timer.stop();
  void _resume() {
    if (!_timer.isAnimating && _timer.value < 1) _timer.forward();
  }

  Future<void> _delete() async {
    _pause();
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete story?', style: AppTextStyles.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel', style: AppTextStyles.body),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(
              'Delete',
              style: AppTextStyles.link.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (sure != true) {
      _resume();
      return;
    }
    _deleted = true;
    if (await vm.deleteCurrent()) {
      _timer.forward(from: 0);
    } else {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = vm.current!;
    final width = MediaQuery.sizeOf(context).width;

    return GestureDetector(
      onTapUp: (d) => d.localPosition.dx < width / 3 ? _previous() : _next(),
      onLongPressStart: (_) => _pause(),
      onLongPressEnd: (_) => _resume(),
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 300) _close();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetworkImageView(image: story.fileName, fit: BoxFit.contain),
          // Сояи боло, то матни сафед хонда шавад.
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.overlay, AppColors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            top: AppSizes.s,
            left: AppSizes.s,
            right: AppSizes.s,
            child: Column(
              children: [
                StoryProgressBars(
                  count: vm.stories.length,
                  index: vm.index,
                  progress: _timer,
                ),
                const SizedBox(height: AppSizes.s),
                Row(
                  children: [
                    AvatarView(
                      image: story.userAvatar,
                      size: AppSizes.avatarSmall,
                    ),
                    const SizedBox(width: AppSizes.s),
                    Flexible(
                      child: Text(
                        vm.isMine ? 'Your story' : story.userName,
                        style: AppTextStyles.username.copyWith(
                          color: AppColors.onDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSizes.s),
                    Text(
                      timeAgo(story.createdAt),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.onDark,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.onDark),
                      onPressed: _close,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: AppSizes.l,
            right: AppSizes.s,
            bottom: AppSizes.s,
            child: vm.isMine ? _mineFooter(story.viewCount) : _otherFooter(),
          ),
        ],
      ),
    );
  }

  /// Story-и худам: шумораи тамошобинон ва нест кардан.
  Widget _mineFooter(int views) => Row(
    children: [
      const Icon(Icons.visibility_outlined, color: AppColors.onDark, size: 20),
      const SizedBox(width: AppSizes.xs),
      Text('$views', style: AppTextStyles.onDark),
      const Spacer(),
      IconButton(
        icon: const Icon(Icons.delete_outline, color: AppColors.onDark),
        onPressed: _delete,
      ),
    ],
  );

  /// Story-и дигарон: ❤.
  Widget _otherFooter() => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      IconButton(
        iconSize: 30,
        icon: Icon(
          vm.isLiked ? Icons.favorite : Icons.favorite_border,
          color: vm.isLiked ? AppColors.like : AppColors.onDark,
        ),
        onPressed: vm.toggleLike,
      ),
    ],
  );
}
