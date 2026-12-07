import 'package:flutter/material.dart';
import 'package:team3/pages/chat/view_models/chat_room_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Аргумент: `chatId` (int).
class ChatRoomView extends StatefulWidget {
  const ChatRoomView({super.key, required this.chatId});

  final int chatId;

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ChatRoomViewModel>(
      create: () => ChatRoomViewModel(widget.chatId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: Column(
          children: [
            Expanded(
              child: StateView(
                viewModel: vm,
                isEmpty: vm.messages.isEmpty,
                onRetry: vm.load,
                emptyText: 'Салом гӯед 👋',
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSizes.m),
                  itemCount: vm.messages.length,
                  itemBuilder: (context, i) {
                    final m = vm.messages[i];
                    final mine = vm.isMine(m);
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          vertical: AppSizes.xs,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.m,
                          vertical: AppSizes.s,
                        ),
                        decoration: BoxDecoration(
                          color: mine
                              ? AppColors.bubbleMine
                              : AppColors.bubbleOther,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusBubble,
                          ),
                        ),
                        child: Text(
                          m.text,
                          style: mine
                              ? AppTextStyles.onDark
                              : AppTextStyles.body,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.s),
                child: TextField(
                  controller: _text,
                  decoration: InputDecoration(
                    hintText: 'Message...',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () async {
                        if (await vm.send(_text.text)) _text.clear();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
