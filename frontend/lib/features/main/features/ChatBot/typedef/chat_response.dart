import 'package:laptrinhdidong/features/main/features/ChatBot/models/chat_message.dart';
import 'package:laptrinhdidong/model/chatbot/chat_message_model.dart';

sealed class ChatResponse {}
sealed class GetMessageHistoryResponse extends ChatResponse {}


class GetMessageHistorySuccess extends GetMessageHistoryResponse {
  final List<ChatMessage> messages;
  final String threadId;

  GetMessageHistorySuccess(this.messages, this.threadId);
}

class GetMessageHistoryFailed extends GetMessageHistoryResponse {
  final String message;

  GetMessageHistoryFailed(this.message);

}

class ChatSuccess extends ChatResponse {
 final ChatMessage message;

 ChatSuccess(this.message);
}

class ChatFailed extends ChatResponse {
  final String message;
  final String? threadId;

  ChatFailed({
    required this.message,
    this.threadId,
  });

  factory ChatFailed.fromMap(Map<String, dynamic> json) {
    return ChatFailed(
      message: json['message'] ?? 'Failed to get response',
      threadId: json['thread_id'],
    );
  }
}


sealed class IntentResponse {}

class IntentSuccess extends IntentResponse {
  final String intent;

  IntentSuccess(this.intent);

  factory IntentSuccess.fromMap(Map<String, dynamic> json) {
    return IntentSuccess(json['intent'] ?? 'unknown');
  }
}

class IntentFailed extends IntentResponse {
  final String message;

  IntentFailed(this.message);

  factory IntentFailed.fromMap(Map<String, dynamic> json) {
    return IntentFailed(json['message'] ?? 'Failed to predict intent');
  }
}
