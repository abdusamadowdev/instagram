import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/view_models/reels_view_model.dart';
import 'package:team3/pages/reels/widgets/reel_comments_sheet.dart';
import 'package:team3/pages/reels/widgets/reel_item.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Reels мисли Instagram: лентаи амудӣ дар тамоми экран, видео худ ба худ бозӣ мекунад.
class ReelsView extends StatelessWidget {
  const ReelsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ReelsViewModel>(
      create: ReelsViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.dark,
        body: Stack(
          children: [
            Positioned.fill(
              child: StateView(
                viewModel: vm,
                isEmpty: vm.reels.isEmpty,
                onRetry: vm.load,
                emptyText: 'Reels пока нет',
                child: _ReelsPager(vm: vm),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.l,
                  AppSizes.m,
                  AppSizes.l,
                  0,
                ),
                child: Row(
                  children: [
                    Text(
                      'Reels',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.onDark,
                        fontSize: 22,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.onDark,
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.camera_alt_outlined,
                      color: AppColors.onDark,
                      size: 28,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelsPager extends StatefulWidget {
  const _ReelsPager({required this.vm});

  final ReelsViewModel vm;

  @override
  State<_ReelsPager> createState() => _ReelsPagerState();
}

class _ReelsPagerState extends State<_ReelsPager> {
  final _pages = PageController();
  bool _animating = false;

  ReelsViewModel get vm => widget.vm;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Чархаки муш / клавиатура дар компютер: маҳз як reel пеш ё қафо.
  Future<void> _goTo(int index) async {
    if (_animating || index < 0 || index >= vm.reels.length) return;
    _animating = true;
    await _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    _animating = false;
  }

  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (e) {
      final dy = (e as PointerScrollEvent).scrollDelta.dy;
      if (dy.abs() >= 1) _goTo(vm.current + (dy > 0 ? 1 : -1));
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _goTo(vm.current + 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _goTo(vm.current - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _share(ReelModel reel) {
    Clipboard.setData(ClipboardData(text: ApiConfig.imageUrl(reel.video)));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Ссылка скопирована')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Listener(
        onPointerSignal: _onWheel,
        child: PageView.builder(
          controller: _pages,
          scrollDirection: Axis.vertical,
          itemCount: vm.reels.length,
          onPageChanged: vm.onPageChanged,
          itemBuilder: (context, i) {
            final reel = vm.reels[i];
            return ReelItem(
              key: ValueKey(reel.id),
              reel: reel,
              isActive: i == vm.current,
              onLike: () => vm.toggleLike(reel),
              onDoubleTapLike: () => vm.likeByDoubleTap(reel),
              onSave: () => vm.addFavorite(reel),
              onFollow: () => vm.toggleFollow(reel),
              onShare: () => _share(reel),
              onComments: () => showReelComments(
                context,
                reel: reel,
                onSend: (text) => vm.addComment(reel, text),
              ),
              onOpenProfile: () => Navigator.pushNamed(
                context,
                AppRoutes.profile,
                arguments: reel.userId,
              ),
            );
          },
        ),
      ),
    );
  }
}
