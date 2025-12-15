import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/repository/chat_repository.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/typedef/chat_response.dart';

final ChatBotControllerProvider = Provider((ref) {
  final repo = ref.read(ChatRepositoryProvider);
  return ChatController(repo: repo);
});



final GetChatHistoryFutureProvider = FutureProvider.family<GetMessageHistoryResponse,String>((ref,userId){
  final controller = ref.read(ChatBotControllerProvider);
  return controller.getChatHistoryController();
});
class ChatController {
  final ChatRepository repo;

  ChatController({required this.repo});

  Future<ChatResponse> sendMessageController(String userId, String question, String threadId) {
    return repo.sendMessage(userId, question, threadId);
  }

  Future<IntentResponse> predictIntentController(String question) {
    return repo.predictIntent(question);
  }





  Future<GetMessageHistoryResponse> getChatHistoryController() {
    return repo.getChatHistory();
  }
}
