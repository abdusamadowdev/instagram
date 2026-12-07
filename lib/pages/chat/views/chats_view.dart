import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/chat/view_models/chats_view_model.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChatsViewModel>(
      create: ChatsViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(title: const Text('Messages')),
        body: StateView(
          viewModel: vm,
          isEmpty: vm.chats.isEmpty,
          onRetry: vm.load,
          emptyText: 'Ҳоло чат нест',
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: ListView.builder(
              itemCount: vm.chats.length,
              itemBuilder: (context, i) {
                final chat = vm.chats[i];
                return ListTile(
                  leading: AvatarView(image: chat.userImage),
                  title: Text(chat.userName, style: AppTextStyles.username),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.chatRoom,
                    arguments: chat.chatId,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
