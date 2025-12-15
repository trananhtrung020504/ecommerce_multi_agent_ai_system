import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/config/app_config.dart';
import 'package:laptrinhdidong/core/services/socket_events.dart';
import 'package:laptrinhdidong/core/storage/token_storage.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/controller/chat_controller.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/models/chat_message.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/typedef/chat_response.dart';
import 'package:laptrinhdidong/core/services/socket_service.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/repository/chat_repository.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/controller/transaction_wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller_async_notifier.dart';


class ChatState {
  final List<ChatMessage> messages;
  final String pendingMessage;
  final bool isLoading;
  final bool isSending;
  final String? error;
  final String threadId;
  final bool isSocketConnected;
  final bool isSocketConnecting;
  final double uploadProgress;
  final bool uploadProgressComplete;

  ChatState({
    this.messages = const [],
    this.pendingMessage = '',
    this.isLoading = false,
    this.isSending = false,
    this.error,
    this.threadId = '',
    this.isSocketConnected = false,
    this.isSocketConnecting = false,
    this.uploadProgress = 0.0,
    this.uploadProgressComplete = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    bool? isSending,
    String? error,
    String? threadId,
    bool? isSocketConnected,
    bool? isSocketConnecting,
    String? pendingMessage,
    double? uploadProgress,
    bool? uploadProgressComplete,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      error: error,
      threadId: threadId ?? this.threadId,
      isSocketConnected: isSocketConnected ?? this.isSocketConnected,
      isSocketConnecting: isSocketConnecting ?? this.isSocketConnecting,
      pendingMessage: pendingMessage ?? this.pendingMessage,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      uploadProgressComplete: uploadProgressComplete ?? this.uploadProgressComplete,
    );
  }
}

class ChatNotifier extends AsyncNotifier<ChatState> {
  late ChatRepository _repo;
  late SocketService _socketService;

  @override
  FutureOr<ChatState> build() async {
    print('[ChatNotifier] build() called');
    _repo = ref.read(ChatRepositoryProvider);
    _socketService = ref.read(socketServiceProvider);

    print('[ChatNotifier] Current socket connected state: ${_socketService.isConnected}');



    print('[ChatNotifier] Setting up socket listeners...');
    _setupSocketListeners();
    print('[ChatNotifier] Socket listeners setup complete');

    final result = await ref.read(ChatBotControllerProvider).getChatHistoryController();

    if(result is GetMessageHistorySuccess){

      return ChatState(
        messages: result.messages,
        threadId: result.threadId,
        isSocketConnected: _socketService.isConnected,
      );
    }


    return ChatState(
      messages: [],
      isSocketConnected: _socketService.isConnected,
    );
  }


  void _setupSocketListeners() {
    print('[Chat] Socket service state: connected=${_socketService.isConnected}');



    if (_socketService.isConnected) {
      print('[Chat]  Socket already connected when setting up listeners!');
      final curState = state.value ?? ChatState();
      state = AsyncData(curState.copyWith(
        isSocketConnected: true,
        isSocketConnecting: false,
      ));
    }


    _socketService.onChatResponse.listen((event) {
      if (event.isValid) _handleSocketResponse(event);
    });


    _socketService.onChatError.listen((event) {
      print('Socket error: ${event.message}');

      final curState = state.value ?? ChatState();
      state = AsyncData(curState.copyWith(
        isLoading: false, 
        isSending: false, 
        pendingMessage: '',
        error: event.message
      ));
    });


    _socketService.onConnectionStatus.listen((event) {
      print('[Chat]  Connection status changed: connected=${event.connected}, reason=${event.reason}');
      final curState = state.value ?? ChatState();
      state = AsyncData(curState.copyWith(
        isSocketConnected: event.connected,
        isSocketConnecting: false,
      ));
      print('[Chat]  State updated: isSocketConnected=${event.connected}');
    });
  }

  Future<void> _autoConnectSocket() async {
    final curState = state.value ?? ChatState();

    if (curState.isSocketConnected || curState.isSocketConnecting) {
      print('[Chat] Socket already connected or connecting, skipping auto-connect');
      return;
    }

    final user = ref.read(UserNotifierStateProvider).value?.user;
    final authToken = await TokenStorage.getAccessToken() ?? '';

    if (user != null && authToken.isNotEmpty) {
      state = AsyncData(curState.copyWith(isSocketConnecting: true));
      try {
        print('[Chat] Auto-connecting socket...');
        print('[Chat] User ID: ${user.id}');
        print('[Chat] Server URL: ${AppConfig.socketIOUrl}');
        print('[Chat] Token exists: ${authToken.isNotEmpty}');

        await _socketService.connect(
          serverUrl: AppConfig.socketIOUrl,
          userId: user.id,
          token: authToken,
        );
        print('[Chat] Socket auto-connect succeeded');
      } catch (e) {
        print('[Chat]  Socket auto-connect failed: $e');
        print('[Chat] Exception type: ${e.runtimeType}');
        print('[Chat] Exception toString: ${e.toString()}');
        state = AsyncData(curState.copyWith(
          isSocketConnecting: false, 
          error: 'Kết nối thất bại: ${e.toString()}'
        ));
      }
    } else {
      print('[Chat]  Missing requirements for socket connection:');
      print('[Chat]   - User: ${user != null ? "OK" : "NULL"}');
      print('[Chat]   - Token: ${authToken.isNotEmpty ? "OK" : "EMPTY"}');
    }
  }

  void _handleSocketResponse(ChatResponseData event) {
    try {
      final chatMessage  = event.data;
      print(' _handleSocketResponse received: Type=${chatMessage.type}, IsBot=${chatMessage.isBot}');
      print('   Message data: userId=${chatMessage.userId}, roomId=${chatMessage.roomId}');

      if (chatMessage is TextMessage) {
        print('    TextMessage with text: "${chatMessage.text}"');
      }

      if(chatMessage is ProductDetailMessage){
        print('    ProductDetailMessage with product ID: "${(chatMessage as ProductDetailMessage).productDetail.id}"');
      }

      if(chatMessage is ErrorMessage){
        print('    ErrorMessage with message: "${(chatMessage as ErrorMessage).message}"');
      }

      final curState = state.value ?? ChatState();
      print('   Current chat state - pending="${curState.pendingMessage}", messages count=${curState.messages.length}');




      final shouldSetIsLoading = !chatMessage.isBot;


      final newState = curState.copyWith(
        messages: [...curState.messages, chatMessage],
        isLoading: shouldSetIsLoading,
        isSending: false,
        uploadProgress: 1.0,
        uploadProgressComplete: false,
        pendingMessage: '',
      );

      state = AsyncData(newState);
      print('   State updated - new messages count=${newState.messages.length}, isLoading=${newState.isLoading}');

      if (_isPaymentSuccessBotMessage(chatMessage)) {
        ref.invalidate(GetTransactionFutureProvider);
        ref.invalidate(WalletControllerAsyncNotifierProvider);
        print('[Chat] Payment success message detected -> invalidated wallet/transaction providers');
      }
    } catch (e) {
      print('   Lỗi parse Bot: $e');
    }
  }

  bool _isPaymentSuccessBotMessage(ChatMessage chatMessage) {
    if (!chatMessage.isBot) return false;
    if (chatMessage is! TextMessage) return false;

    final lowerText = chatMessage.text.toLowerCase();
    return lowerText.contains('thanh toán zalopay thành công') ||
        lowerText.contains('thanh toan zalopay thanh cong');
  }



  Future<void> sendMessage(String question,String threadId) async {
    if (question.trim().isEmpty) return;

    final user = ref.read(UserNotifierStateProvider).value?.user;
    if (user == null) {
      final curState = state.value ?? ChatState();
      state = AsyncData(curState.copyWith(error: 'Vui lòng đăng nhập'));
      return;
    }

    final curState = state.value ?? ChatState();

    state = AsyncData(curState.copyWith(
      isLoading: false, 
      isSending: true,
      pendingMessage: question,
      uploadProgress: 0.0,
      error: null
    ));


    _animateUploadProgress();

    try {


      if (!_socketService.isConnected) {
        await _autoConnectSocket();
        await Future.delayed(const Duration(milliseconds: 500));
      }


      _socketService.sendChatMessage(
        question: question,
        threadId: threadId,
      );
    } catch (e) {
      state = AsyncData((state.value!).copyWith(
        isLoading: false, 
        isSending: false,
        uploadProgress: 0.0,
        uploadProgressComplete: false,
        error: e.toString()
      ));
    }
  }


  void _animateUploadProgress() {
    Future.delayed(Duration.zero, () async {
      final duration = Duration(milliseconds: 3000);
      final steps = 100;
      final stepDuration = duration ~/ steps;

      for (int i = 0; i <= steps; i++) {
        final curState = state.value ?? ChatState();
        final progress = i / steps;
        state = AsyncData(curState.copyWith(uploadProgress: progress));
        await Future.delayed(stepDuration);
      }


      var curState = state.value ?? ChatState();
      state = AsyncData(curState.copyWith(
        uploadProgress: 1.0,
        uploadProgressComplete: true,
      ));


    });
  }


  Future<void> manualReconnect() async {
    print(' Manual reconnect triggered by user');
    _socketService.disconnect();
    await Future.delayed(const Duration(milliseconds: 500));
    await _autoConnectSocket();
  }

}


final chatProvider = AsyncNotifierProvider<ChatNotifier, ChatState>(() {
  return ChatNotifier();
});