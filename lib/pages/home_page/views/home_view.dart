import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/home_page/view_models/home_view_model.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Лентаи асосӣ. [header] — сатри stories, ки `navigation/main_shell.dart` медиҳад
/// (Home папкаи stories-ро import намекунад).
class HomeView extends StatelessWidget {
  const HomeView({super.key, this.header});

  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HomeViewModel>(
      create: HomeViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: const Text('Instagram', style: AppTextStyles.logo),
          actions: [
            IconButton(
              icon: const Icon(Icons.send_outlined),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.chats),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: vm.load,
          child: ListView(
            children: [
              ?header,
              StateView(
                viewModel: vm,
                isEmpty: vm.posts.isEmpty,
                onRetry: vm.load,
                emptyText: 'Касеро follow кунед, то постҳояш дар ин ҷо бошанд',
                // TODO(home_page): PostCard-ро дар widgets/ созед.
                child: Column(
                  children: [
                    for (final post in vm.posts)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: AvatarView(image: post.userImage),
                            title: Text(
                              post.userName,
                              style: AppTextStyles.username,
                            ),
                          ),
                          AspectRatio(
                            aspectRatio: 1,
                            child: NetworkImageView(
                              image: post.images.isEmpty
                                  ? null
                                  : post.images.first,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              post.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                            onPressed: () => vm.toggleLike(post),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.postDetails,
                              arguments: post.id,
                            ),
                            child: Text('Шарҳҳо (${post.commentCount})'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
