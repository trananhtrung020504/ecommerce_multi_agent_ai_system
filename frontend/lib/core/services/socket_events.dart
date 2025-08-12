import 'package:laptrinhdidong/features/main/features/ChatBot/models/chat_message.dart';
import 'package:laptrinhdidong/features/main/features/ChatBot/typedef/chat_response.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';






sealed class SocketEventData {
  const SocketEventData();
}


class ChatResponseData extends SocketEventData {
  final ChatMessage data;

  const ChatResponseData({
    required this.data,
  });

  factory ChatResponseData.fromMap(Map<String,dynamic> json) {
    final rawData = json['data'] ?? {};
    print(' ChatResponseData.fromMap received: $rawData');
    final parsedMessage = ChatMessage.fromJson(rawData);
    print(' ChatResponseData parsed to: ${parsedMessage.type}');
    return ChatResponseData(
      data: parsedMessage,
    );
  }



  bool get isValid {
    final msg = data;
    if (msg is TextMessage) {
      return msg.text.trim().isNotEmpty;
    } else if (msg is ProductListMessage) {


      return msg.message.trim().isNotEmpty;
    } else if (msg is ProductDetailMessage){
      return msg.productDetail.id.isNotEmpty;
    } else if (msg is OrderDetailMessage){
      return msg.orderId.trim().isNotEmpty;
    } else if (msg is DepositQrMessage) {
      return msg.orderUrl.trim().isNotEmpty;
    }
    else if (msg is ErrorMessage) {
      return msg.message.trim().isNotEmpty;
    } 
    return false;
  }
}


class ChatErrorData extends SocketEventData {
  final bool success;
  final String message;

  const ChatErrorData({
    required this.success,
    required this.message,
  });

  factory ChatErrorData.fromMap(Map<String, dynamic> map) {
    return ChatErrorData(
      success: map['success'] ?? false,
      message: map['message'] ?? 'Unknown error occurred',
    );
  }


  bool get isAuthError => message.contains('Token') || message.contains('401');
}


class ChatHistoryData extends SocketEventData {
  final bool success;
  final List<Map<String, dynamic>> messages;
  final String? threadId;
  final String? roomName;

  const ChatHistoryData({
    required this.success,
    this.messages = const [],
    this.threadId,
    this.roomName,
  });

  factory ChatHistoryData.fromMap(Map<String, dynamic> map) {
    final messages = (map['data']?['messages'] as List?)
        ?.map((m) => m as Map<String, dynamic>)
        .toList() ?? [];

    return ChatHistoryData(
      success: map['success'] ?? false,
      messages: messages,
      threadId: map['data']?['threadId'] as String?,
      roomName: map['data']?['roomName'] as String?,
    );
  }
}


class ChatClearedData extends SocketEventData {
  final bool success;
  final String message;

  const ChatClearedData({
    required this.success,
    required this.message,
  });

  factory ChatClearedData.fromMap(Map<String, dynamic> map) {
    return ChatClearedData(
      success: map['success'] ?? false,
      message: map['message'] ?? 'Chat cleared',
    );
  }
}


class ConnectionStatusData extends SocketEventData {
  final bool connected;
  final String? reason;

  const ConnectionStatusData({
    required this.connected,
    this.reason,
  });
}


class PaymentSuccessData extends SocketEventData {
  final String transactionCode;
  final int amount;
  final String transactionNo;
  final int balanceBefore;
  final int balanceAfter;
  final String paidAt;
  final String type;

  const PaymentSuccessData({
    required this.transactionCode,
    required this.amount,
    required this.transactionNo,
    this.balanceBefore = 0,
    required this.balanceAfter,
    required this.paidAt,
    required this.type,
  });

  factory PaymentSuccessData.fromMap(Map<String, dynamic> map) {
    return PaymentSuccessData(
      transactionCode: map['transactionCode'] ?? '',
      amount: (map['amount'] is double) ? (map['amount'] as double).toInt() : (map['amount'] ?? 0) as int,
      transactionNo: map['transactionNo'] ?? '',
      balanceBefore: (map['balanceBefore'] is double) ? (map['balanceBefore'] as double).toInt() : (map['balanceBefore'] ?? 0) as int,
      balanceAfter: (map['balanceAfter'] is double) ? (map['balanceAfter'] as double).toInt() : (map['balanceAfter'] ?? 0) as int,
      paidAt: map['paidAt'] ?? '',
      type: map['type'] ?? 'DEPOSIT',
    );
  }
}
