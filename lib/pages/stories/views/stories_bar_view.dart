import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/stories/view_models/stories_bar_view_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Сатри уфуқии stories дар болои Home.
class StoriesBarView extends StatelessWidget {
  const StoriesBarView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<StoriesBarViewModel>(
      create: StoriesBarViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => SizedBox(
        height: 110,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.m,
            vertical: AppSizes.s,
          ),
          itemCount: vm.users.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSizes.m),
          itemBuilder: (context, i) {
            final user = vm.users[i];
            return GestureDetector(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.storyViewer,
                arguments: user.userId,
              ),
              child: Column(
                children: [
                  AvatarView(
                    image: user.userImage,
                    size: AppSizes.avatarStory,
                    hasStory: true,
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(user.userName, style: AppTextStyles.caption),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
