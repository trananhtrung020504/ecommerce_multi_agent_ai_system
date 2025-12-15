import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/models/chat_message.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/typedef/chat_response.dart';
import 'package:laptrinhdidong/model/chatbot/chat_message_model.dart';
import 'package:laptrinhdidong/core/services/socket_service.dart';
import 'package:laptrinhdidong/core/config/app_config.dart';



final ChatBotDioProvider = Provider((ref) {
  return Dio(
    BaseOptions(
      baseUrl: AppConfig.pythonBackendUrl,
      headers: {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

final ChatRepositoryProvider = Provider((ref) {
  final chatBotDio = ref.read(ChatBotDioProvider);
  final dio = ref.read(DioClientProvider);
  final socketService = ref.read(socketServiceProvider);
  return ChatRepository(chatbotDio: chatBotDio,dio: dio, socketService: socketService);
});

class ChatRepository {
  final Dio chatbotDio;
  final Dio dio;
  final SocketService socketService;

  ChatRepository({
    required this.chatbotDio,
    required this.socketService,
    required this.dio,
  });

  Future<void> sendMessageSocket({
    required String question,
    required String threadId,
  }) async {
    try {
      socketService.sendChatMessage(
        question: question,
        threadId: threadId,
      );
      print(' Message sent via Socket.IO');
    } catch (e) {
      print(' Error sending message via Socket.IO: $e');
      rethrow;
    }
  }

  Future<ChatResponse> sendMessage(String userId, String question, String threadId) async {
    try {
      final response = await dio.post(
        '/chat',
        data: {
          'question': question,
          'thread_id': threadId,
          'user_id': userId,
        },
      );

      final resData = response.data;
      print('Data trả về khi chat bot: $resData');
      final checkCondition = resData is Map<String, dynamic> && resData['type'] != null && resData['message'] != null;

      if(checkCondition){
        final message = ChatMessage.fromJson(resData);
        return ChatSuccess(message);
      }

      return ChatFailed(message: resData['message'] ?? 'Failed to get response', threadId: threadId);



    } on DioException catch (e, stackTrace) {
      print(' Lỗi khi Send Message ở ChatRepository');
      print('Lỗi ở DIO: $e');
      print('StackTrace: $stackTrace');

      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return ChatFailed(
          message: resData['message'],
          threadId: threadId,
        );
      }
      return ChatFailed(
        message: e.message ?? 'Network error occurred',
        threadId: threadId,
      );
    } catch (e, stackTrace) {
      print(' Lỗi khi Send Message ở ChatRepository (không phải DIO)');
      print('Chi tiết: $e');
      print('StackTrace: $stackTrace');
      return ChatFailed(
        message: e.toString(),
        threadId: threadId,
      );
    }
  }

  Future<IntentResponse> predictIntent(String question) async {
    try {
      final response = await dio.get(
        '/intent',
        queryParameters: {'question': question},
      );

      print(' Predict Intent ở ChatRepository: Data -> ${response.data}');

      if (response.statusCode == 200) {
        return IntentSuccess.fromMap(response.data);
      } else {
        return IntentFailed('Failed with status code ${response.statusCode}');
      }
    } on DioException catch (e, stackTrace) {
      print(' Lỗi khi Predict Intent ở ChatRepository');
      print('Lỗi ở DIO: $e');
      print('StackTrace: $stackTrace');
      return IntentFailed(e.message ?? 'Network error');
    } catch (e, stackTrace) {
      print('Lỗi khi Predict Intent ở ChatRepository (không phải DIO)');
      print('Chi tiết: $e');
      print('StackTrace: $stackTrace');
      return IntentFailed(e.toString());
    }
  }






























  Future<GetMessageHistoryResponse> getChatHistory() async {
    try {
      final res = await dio.get('/chat/bot/get-history');

      final resData = res.data;

      print('Dữ liệu khi lấy danh sách hội thoại chat bot: $resData');

      final checkCondition = res.statusCode == 200 && resData is Map<String,dynamic> && resData['messages'] is List && resData['threadId'] != null;

      print('Kết quả check điều kiện dữ liệu chat history: $checkCondition');
      if (checkCondition) {
        final messages = (resData['messages'] as List).map((message) => ChatMessage.fromJson(message)).toList();
        final threadId = resData['threadId'] as String;
        return GetMessageHistorySuccess(messages,threadId);
      }
      return GetMessageHistoryFailed('Dữ liệu trả về không đúng định dạng');
    } on DioException catch (e, stackTrace) {
      print(' Lỗi khi Get Chat History ở ChatRepository');
      print('Lỗi ở DIO: $e');
      print('StackTrace: ${e.stackTrace}');
      print('RuntimteType: ${e.runtimeType}');
      return GetMessageHistoryFailed(e.message ?? 'Network error');
    } catch (e, stackTrace) {
      print(' Lỗi khi Get Chat History ở ChatRepository');
      print('Không phải lỗi Dio');
      print('Chi tiết lỗi: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackTrace: $stackTrace');
      return GetMessageHistoryFailed('Failed to fetch chat history');
    }
  }

















}
