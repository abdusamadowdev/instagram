import 'package:team3/pages/chat/models/chat_model.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class ChatsViewModel extends BaseViewModel {
  ChatsViewModel({ChatService? service}) : _service = service ?? ChatService();

  final ChatService _service;

  List<ChatModel> chats = [];

  Future<void> load() => run(() async {
    chats = await _service.getChats();
  });

  Future<void> deleteChat(int chatId) async {
    if (await run(() => _service.deleteChat(chatId))) await load();
  }

  // TODO(chat): ҷустуҷӯи корбар (searchUsers) ва createChat.
}
