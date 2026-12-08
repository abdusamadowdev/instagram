import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/pages/home_page/view_models/post_details_view_model.dart';
import 'package:team3/pages/home_page/widgets/comment_input.dart';
import 'package:team3/pages/home_page/widgets/comment_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/error_view.dart';
import 'package:team3/shared/widgets/loading_view.dart';

/// Панели шарҳҳо аз поён — мисли Instagram (лента дар зер мемонад).
/// Шумораи нави шарҳҳоро бармегардонад (ё null, агар бор нашуда бошад).
Future<int?> showCommentsSheet(
  BuildContext context,
  int postId, {
  PostDetailsViewModel Function()? createViewModel,
}) async {
  int? latestCount;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => CommentsSheet(
      postId: postId,
      createViewModel: createViewModel,
      onCount: (n) => latestCount = n,
    ),
  );
  return latestCount;
}

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({
    super.key,
    required this.postId,
    this.createViewModel,
    this.onCount,
  });

  final int postId;
  final PostDetailsViewModel Function()? createViewModel;

  /// Шумораи ҳозираи шарҳҳо (барои навсозии «View all N comments» дар лента).
  final ValueChanged<int>? onCount;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// «Reply» → «@username » дар майдон ва клавиатура мебарояд.
  void _reply(CommentModel c) {
    final mention = '@${c.userName} ';
    _input.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PostDetailsViewModel>(
      create:
          widget.createViewModel ?? () => PostDetailsViewModel(widget.postId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        if (vm.post != null) widget.onCount?.call(vm.comments.length);
        return Padding(
          // Вақте клавиатура мебарояд, майдони навиштан болотар меравад.
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.95,
            builder: (context, scroll) => Column(
              children: [
                const _Handle(),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizes.m),
                  child: Text('Comments', style: AppTextStyles.title),
                ),
                const Divider(),
                Expanded(child: _list(context, vm, scroll)),
                CommentInput(
                  onSend: vm.addComment,
                  isSending: vm.isSending,
                  controller: _input,
                  focusNode: _focus,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _list(
    BuildContext context,
    PostDetailsViewModel vm,
    ScrollController scroll,
  ) {
    if (vm.post == null && vm.isLoading) return const LoadingView();
    if (vm.post == null && vm.error != null) {
      return ErrorView(message: vm.error!, onRetry: vm.load);
    }
    if (vm.comments.isEmpty) {
      return ListView(
        controller: scroll,
        children: const [
          SizedBox(height: AppSizes.xxl),
          Text(
            'No comments yet',
            style: AppTextStyles.title,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSizes.xs),
          Text(
            'Start the conversation.',
            style: AppTextStyles.secondary,
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.only(top: AppSizes.xs),
      itemCount: vm.comments.length,
      itemBuilder: (context, i) {
        final c = vm.comments[i];
        return CommentTile(
          comment: c,
          onUserTap: () => _openUser(context, c),
          onReply: () => _reply(c),
          onDelete: vm.canDelete(c)
              ? () => _confirmDelete(context, vm, c)
              : null,
        );
      },
    );
  }

  void _openUser(BuildContext context, CommentModel c) {
    if (c.userId.isEmpty) return;
    Navigator.pop(context);
    Navigator.pushNamed(context, AppRoutes.profile, arguments: c.userId);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PostDetailsViewModel vm,
    CommentModel c,
  ) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete comment?', style: AppTextStyles.title),
        content: Text(c.text, style: AppTextStyles.secondary),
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
    if (sure == true) await vm.deleteComment(c);
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 4,
    margin: const EdgeInsets.only(top: AppSizes.s),
    decoration: BoxDecoration(
      color: AppColors.storySeen,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}
