import 'package:flutter/material.dart';
import 'package:team3/pages/stories/view_models/story_viewer_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Экрани пурраи story. Аргумент: `userId` (String).
class StoryViewerView extends StatelessWidget {
  const StoryViewerView({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<StoryViewerViewModel>(
      create: () => StoryViewerViewModel(userId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.dark,
        body: SafeArea(
          child: StateView(
            viewModel: vm,
            isEmpty: vm.current == null,
            onRetry: vm.load,
            child: GestureDetector(
              onTapUp: (details) {
                final half = MediaQuery.sizeOf(context).width / 2;
                if (details.localPosition.dx < half) {
                  vm.previous();
                } else if (!vm.next()) {
                  Navigator.pop(context);
                }
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetworkImageView(
                    image: vm.current?.fileName,
                    fit: BoxFit.contain,
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Text(
                      vm.current?.userName ?? '',
                      style: AppTextStyles.onDark,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.onDark),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
