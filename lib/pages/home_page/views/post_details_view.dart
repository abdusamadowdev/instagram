import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/view_models/post_details_view_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Пост + шарҳҳо. Аргумент: `postId` (int).
class PostDetailsView extends StatefulWidget {
  const PostDetailsView({super.key, required this.postId});

  final int postId;

  @override
  State<PostDetailsView> createState() => _PostDetailsViewState();
}

class _PostDetailsViewState extends State<PostDetailsView> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PostDetailsViewModel>(
      create: () => PostDetailsViewModel(widget.postId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final post = vm.post;
        return Scaffold(
          appBar: AppBar(title: const Text('Пост')),
          body: StateView(
            viewModel: vm,
            isEmpty: post == null,
            onRetry: vm.load,
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      if (post != null) ...[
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
                        Padding(
                          padding: const EdgeInsets.all(AppSizes.m),
                          child: Text(post.content, style: AppTextStyles.body),
                        ),
                        for (final c in post.comments)
                          ListTile(
                            leading: AvatarView(
                              image: c.userImage,
                              size: AppSizes.avatarSmall,
                            ),
                            title: Text(
                              c.userName,
                              style: AppTextStyles.username,
                            ),
                            subtitle: Text(c.text, style: AppTextStyles.body),
                          ),
                      ],
                    ],
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.s),
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: 'Шарҳ нависед...',
                        suffixIcon: TextButton(
                          onPressed: () async {
                            if (await vm.addComment(_commentController.text)) {
                              _commentController.clear();
                            }
                          },
                          child: const Text('Фиристодан'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
