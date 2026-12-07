import 'package:team3/pages/chat/models/message_model.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

class ChatRoomViewModel extends BaseViewModel {
  ChatRoomViewModel(this.chatId, {ChatService? service})
    : _service = service ?? ChatService();

  final int chatId;
  final ChatService _service;

  List<MessageModel> messages = [];

  bool isMine(MessageModel m) => m.userId == TokenStorage.userId;

  Future<void> load() => run(() async {
    messages = await _service.getMessages(chatId);
  });

  Future<bool> send(String text) async {
    if (text.trim().isEmpty) return false;
    final ok = await run(() => _service.sendMessage(chatId, text: text.trim()));
    if (ok) await load();
    return ok;
  }

  // TODO(chat): deleteMessage, фиристодани расм, навсозӣ ҳар 5 сония (Timer).
}
