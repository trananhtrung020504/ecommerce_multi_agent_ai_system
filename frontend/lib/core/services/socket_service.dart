import 'package:laptrinhdidong/core/socket_event/socket_event.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/models/chat_message.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'socket_events.dart';




final socketServiceProvider = Provider<SocketService>((ref) {
  final service = SocketService();

  ref.onDispose(() {
    service.dispose();
  });
  return service;
});





class SocketService {
  late IO.Socket socket;
  bool _listenersSetup = false;


  final StreamController<ChatResponseData> _onChatResponseController =StreamController<ChatResponseData>.broadcast();
  final StreamController<ChatErrorData> _onChatErrorController =StreamController<ChatErrorData>.broadcast();
  final StreamController<ChatHistoryData> _onChatHistoryController =StreamController<ChatHistoryData>.broadcast();
  final StreamController<ChatClearedData> _onChatClearedController =StreamController<ChatClearedData>.broadcast();
  final StreamController<ConnectionStatusData> _onConnectionStatusController =StreamController<ConnectionStatusData>.broadcast();
  final StreamController<PaymentSuccessData> _onPaymentSuccessController =StreamController<PaymentSuccessData>.broadcast();

  bool _isConnected = false;

  bool get isConnected => _isConnected;

  String? get socketId => _isConnected ? socket.id : null;


  Stream<ChatResponseData> get onChatResponse => _onChatResponseController.stream;
  Stream<ChatErrorData> get onChatError => _onChatErrorController.stream;
  Stream<ChatHistoryData> get onChatHistory => _onChatHistoryController.stream;
  Stream<ChatClearedData> get onChatCleared => _onChatClearedController.stream;
  Stream<ConnectionStatusData> get onConnectionStatus => _onConnectionStatusController.stream;
  Stream<PaymentSuccessData> get onPaymentSuccess => _onPaymentSuccessController.stream;


  Future<void> connect({
    required String serverUrl,
    required String userId,
    required String token,
  }) async {
    try {
      print('[Socket] Connecting to: $serverUrl');


      String connectUrl = serverUrl;
      if (serverUrl.contains('localhost') || serverUrl.contains('127.0.0.1')) {
        connectUrl = serverUrl.replaceFirst('localhost', '10.0.2.2');
        print('[Socket] Emulator detected: Using $connectUrl');
      }

      socket = IO.io(
        connectUrl,
        IO.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .enableReconnection()
            .setReconnectionDelay(1000)
            .setReconnectionDelayMax(5000)
            .setReconnectionAttempts(10)
            .build(),
      );




      socket.auth = {'token': token};


      socket.onConnect((_) {
        print(' [Socket] onConnect callback triggered!');
        _isConnected = true;
        print('[Socket] _isConnected set to true');
        _onConnectionStatusController.add(
          const ConnectionStatusData(connected: true),
        );
        print('[Socket] Connection status broadcast sent');
      });


      socket.onDisconnect((_) {
        _isConnected = false;
        _onConnectionStatusController.add(
          const ConnectionStatusData(connected: false, reason: 'Disconnected'),
        );
      });


      socket.on('reconnect', (_) {
        _isConnected = true;
        _onConnectionStatusController.add(
          const ConnectionStatusData(connected: true),
        );
      });


      socket.onConnectError((error) {
        print(' Socket.IO Connection Error: $error');
        print('[DEBUG] Error details: ${error.toString()}');
        print('[DEBUG] Error runtimeType: ${error.runtimeType}');
        if (error is Exception) {
          print('[DEBUG] Is a dart Exception');
        }
        _isConnected = false;
        _onConnectionStatusController.add(
          ConnectionStatusData(
            connected: false,
            reason: 'Connection error: $error',
          ),
        );
      });


      socket.on('disconnect', (reason) {
        print('Socket disconnect reason: $reason');
      });


      socket.on('authentication_error', (data) {
        print('Authentication error from server: $data');
        _isConnected = false;
      });


      if (!_listenersSetup) {
        _setupEventListeners();
        _listenersSetup = true;
      }



      if (socket.connected && !_isConnected) {
        print(' [Socket] socket.connected=true but _isConnected=false, emitting status...');
        _isConnected = true;
        _onConnectionStatusController.add(
          const ConnectionStatusData(connected: true),
        );
      }


      await Future.delayed(const Duration(seconds: 3), () {
        if (!_isConnected) {
          print('️ Connection timeout after 3s, checking socket.connected...');

          if (socket.connected) {
            print(' Socket is actually connected! (callback not triggered earlier)');
            _isConnected = true;
            _onConnectionStatusController.add(
              const ConnectionStatusData(connected: true),
            );
          } else {
            print(' Socket still not connected after 3s');
          }
        }
      });

    } catch (e) {
      print('Socket error: $e');
      _isConnected = false;
      rethrow;
    }
  }


  void _setupEventListeners() {

    socket.on('chat:user-chat-success',(data){

      try {
        final event = ChatResponseData.fromMap(data);
        print('[Socket] ChatResponseData created successfully, adding to stream...');
        _onChatResponseController.add(event);
        print('[Socket] Event added to _onChatResponseController stream');
      } catch (e) {
        print('Error handling chat response: $e');
      }
    });

    socket.on('ai:response',(data) {

      try {
        final event = ChatResponseData.fromMap(data);
        print('[Socket] ChatResponseData created successfully, adding to stream...');
        _onChatResponseController.add(event);
        print('[Socket] Event added to _onChatResponseController stream');
      } catch (e) {
        print('Error handling ai response: $e');
      }
    });













    socket.on('chat:error', (data) {
      try {
        final event = ChatErrorData.fromMap(data as Map<String, dynamic>);
        _onChatErrorController.add(event);
      } catch (e) {
        print('Error handling chat error: $e');
      }
    });


    socket.on('chat:history:response', (data) {
      try {
        final event = ChatHistoryData.fromMap(data as Map<String, dynamic>);
        _onChatHistoryController.add(event);
      } catch (e) {
        print(' Error parsing chat history: $e');
      }
    });

    socket.on('chat:clear:response', (data) {
      try {
        final event = ChatClearedData.fromMap(data as Map<String, dynamic>);
        _onChatClearedController.add(event);
      } catch (e) {
        print(' Error parsing chat cleared: $e');
      }
    });


    socket.on('payment:success', (data) {
      try {
        final event = PaymentSuccessData.fromMap(data as Map<String, dynamic>);
        print('[Socket] Payment success event received: ${event.transactionCode}');
        _onPaymentSuccessController.add(event);
      } catch (e) {
        print('[Socket] Error parsing payment success: $e');
        print('[Socket] Raw data: $data');
      }
    });
  }

  void emit(SocketEvent event, Map<String, dynamic> data) {
    if (!_isConnected) {
      print(' Socket not connected, cannot emit: ${event.value}');
      print('   Data would have been: $data');
      return;
    }
    try {
      socket.emit(event.value, data);
      print(' Emitted ${event.value}: $data');
    } catch (e) {
      print(' Error emitting ${event.value}: $e');
    }
  }


  void sendChatMessage({
    required String question,
    required String threadId,
  }) {
    emit(
      SocketEvent.chatSend,
      {
        'question': question,
        'threadId': threadId,
      },
    );
  }


  void requestChatHistory({int limit = 50}) {
    emit(
      SocketEvent.chatHistory,
      {'limit': limit},
    );
  }


  void clearChatHistory() {
    emit(SocketEvent.chatClear, {});
  }


  void disconnect() {
    print(' Disconnecting socket...');
    try {
      socket.disconnect();
    } catch (e) {
      print(' Error disconnecting socket: $e');
    }
    _isConnected = false;
  }


  void dispose() {
    print('[Socket] Disposing socket service...');
    try {

      if (_isConnected) {
        socket.disconnect();
      }


      _onChatResponseController.close();
      _onChatErrorController.close();
      _onChatHistoryController.close();
      _onChatClearedController.close();
      _onConnectionStatusController.close();
      _onPaymentSuccessController.close();

      _isConnected = false;
      _listenersSetup = false;
      print('[Socket] Socket service disposed successfully');
    } catch (e) {
      print('[Socket] Error disposing socket service: $e');
    }
  }
}
