
import 'package:laptrinhdidong/model/product/product_model.dart';

abstract class ChatMessage {
  final String userId;
  final String roomId;
  final bool isBot;
  final String type;
  final DateTime timeSent;
  final interrupted = false;
  ChatMessage(this.type, this.isBot, this.userId, this.roomId, this.timeSent);


  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final type = json['type'];
    switch (type) {



      case 'user_question': 
        return TextMessage.fromJson(json);
      case 'answer_question':  
        return TextMessage.fromJson(json);
      case 'products_query':  
        return ProductListMessage.fromJson(json);
      case 'products_suggestion':  
        return ProductListMessage.fromJson(json);
      case 'product_detail': 
        return ProductDetailMessage.fromJson(json);
      case 'order_detail': 
        return OrderDetailMessage.fromJson(json);
      case 'deposit_qr':
        return DepositQrMessage.fromJson(json);
      case 'unknown':
        return TextMessage.fromJson(json);
      default:

        DateTime parsedTime = DateTime.now();
        try {
          if (json['createdAt'] != null) {
            parsedTime = DateTime.parse(json['createdAt']).toLocal();
          }
        } catch (e) {
          print('Error parsing createdAt in default case: ${json['createdAt']} - $e');
        }

        return ErrorMessage(
          type: json['type'] ?? 'error',
          isBot: json['isBot'] == true ? true : false,
          userId: json['userId'] ?? '',
          roomId: json['roomId'] ?? '',
          message: json['message'] ?? 'An error occurred',
          timeSent: parsedTime,
        );
    }
  }

  Map<String, dynamic> toJson();
}




class TextMessage extends ChatMessage {
  final String id;
  final String text;

  TextMessage({
    required String type,
    required bool isBot,
    required String userId,
    required String roomId,
    required DateTime timeSent,


    required this.text,
    required this.id,
  }) : super(type, isBot, userId, roomId, timeSent);

  factory TextMessage.fromJson(Map<String, dynamic> json) {

    DateTime parsedTime = DateTime.now();
    try {
      if (json['createdAt'] != null) {
        parsedTime = DateTime.parse(json['createdAt']).toLocal();
      }
    } catch (e) {
      print('Error parsing createdAt: ${json['createdAt']} - $e');
    }

    return TextMessage(
      type: json['type'] ?? 'answer_question',
      isBot: json['isBot'] == true ? true : false,
      userId: json['userId'] ?? '',
      roomId: json['roomId'] ?? '',
      timeSent: parsedTime,
      text: json['message'] ?? '',
      id: json['_id'] ?? '',

    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'isBot': isBot,
    'userId': userId,
    'roomId': roomId,
    'timeSent': timeSent,
    'message': text,
    'id': id,
  };
}


class ProductDetailMessage extends ChatMessage {
  final String message;
  final ProductItem productDetail;

  ProductDetailMessage({
    required String type,
    required bool isBot,
    required String userId,
    required String roomId,
    required DateTime timeSent,
    required this.productDetail,
    required this.message,
  }) : super(type, isBot, userId, roomId, timeSent);

  factory ProductDetailMessage.fromJson(Map<String, dynamic> json) {

    DateTime parsedTime = DateTime.now();
    try {
      if (json['createdAt'] != null) {
        parsedTime = DateTime.parse(json['createdAt']).toLocal();
      }
    } catch (e) {
      print('Error parsing createdAt in ProductDetailMessage: ${json['createdAt']} - $e');
    }

    return ProductDetailMessage(
      type: json['type'] ?? 'product_detail',
      isBot: json['isBot'] == true ? true : false,
      userId: json['userId'] ?? '',
      roomId: json['roomId'] ?? '',
      timeSent: parsedTime,
      productDetail: ProductItem.fromJson(json['content'] ?? {}),
      message: json['message'] ?? '',
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'isBot': isBot,
    'userId': userId,
    'roomId': roomId,
    'timeSent': timeSent,
    'content': productDetail.toJson(),
    'message': message,

  };
}

class ProductItem {
  final String id;
  final String productCode;
  final String name;
  final int price;
  final String gender;
  final double averageScore;
  final int stock;
  final ProductImage thumbnail;
  final bool isHot;
  final String size;

  ProductItem({
    required this.id, 
    required this.productCode, 
    required this.name, 
    required this.price, 
    required this.gender, 
    required this.averageScore, 
    required this.stock, 
    required this.thumbnail, 
    required this.isHot, 
    required this.size
  }) : super();


  factory ProductItem.fromJson(Map<String, dynamic> json) {

    DateTime parsedTime = DateTime.now();
    try {
      if (json['createdAt'] != null) {
        parsedTime = DateTime.parse(json['createdAt']).toLocal();
      }
    } catch (e) {
      print('Error parsing createdAt in ProductItem: ${json['createdAt']} - $e');
    }

    return ProductItem(
      id: json['_id'] ?? '',
      productCode: json['productCode'] ?? '',
      name: json['name'] ?? '',
      price: json['price'] ?? 0,
      gender: json['gender'] ?? '',
      averageScore: (json['averageScore'] != null) ? (json['averageScore'] as num).toDouble() : 0.0,
      stock: json['stock'] ?? 0,
      thumbnail: json['thumbnail'] != null ? ProductImage.fromJson(json['thumbnail']) : ProductImage(publicId: '', source: '',type: ''),
      isHot: json['isHot'] ?? false,
      size: json['size'] ?? '',
    );
  }


  ProductItem copyWith({
    String? id, 
    String? productCode, 
    String? name, 
    int? price, 
    String? gender, 
    double? averageScore, 
    int? stock, 
    ProductImage? thumbnail, 
    bool? isHot, 
    String? size
  }) {
    return ProductItem(
      id: id ?? this.id,
      productCode: productCode ?? this.productCode,
      name: name ?? this.name,
      price: price ?? this.price, 
      gender: gender ?? this.gender,
      averageScore: averageScore ?? this.averageScore,
      stock: stock ?? this.stock,
      thumbnail: thumbnail ?? this.thumbnail,
      isHot: isHot ?? this.isHot,
      size: size ?? this.size,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'id': id,
    'productCode': productCode,
    'name': name,
    'price': price,
    'gender': gender,
    'averageScore': averageScore,
    'stock': stock,
    'thumbnail': thumbnail,
    'isHot': isHot,
    'size': size,
  };



}


class ProductListMessage extends ChatMessage {
  final List<ProductItem> products;
  final String message;

  ProductListMessage({
    required String type,
    required bool isBot,
    required String userId,
    required String roomId,
    required DateTime timeSent,

    required this.products,
    required this.message
  }) : super(type, isBot, userId, roomId, timeSent);

  factory ProductListMessage.fromJson(Map<String, dynamic> json) {  

    DateTime parsedTime = DateTime.now();
    try {
      if (json['createdAt'] != null) {
        parsedTime = DateTime.parse(json['createdAt']).toLocal();
      }
    } catch (e) {
      print('Error parsing createdAt in ProductListMessage: ${json['createdAt']} - $e');
    }

    return ProductListMessage(
      type: json['type'] ?? 'products',
      isBot: json['isBot'] == true ? true : false,
      userId: json['userId'] ?? '',
      roomId: json['roomId'] ?? '',
      timeSent: parsedTime,
      message: json['message'] ?? '',
      products: (json['content'] is List) ? List<ProductItem>.from(json['content'].map((p) => ProductItem.fromJson(p)) ?? []) : [],
    );
  }

  ProductListMessage copyWith({List<ProductItem>? products, String? message}) {
    return ProductListMessage(
      type: type,
      isBot: isBot,
      userId: userId,
      roomId: roomId,
      timeSent: timeSent,
      products: products ?? this.products,
      message: message ?? this.message,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'isBot': isBot,
      'userId': userId,
      'roomId': roomId,
      'timeSent': timeSent,
      'message': message,
      'content': products.map((p) => {
        'id': p.id,
        'productCode': p.productCode,
        'name': p.name,
        'price': p.price,
        'gender': p.gender,
        'averageScore': p.averageScore,   
      }).toList(),
    };
  }

}


class OrderItem {
  final int quantity;
  final int price;
  final Product product;

  OrderItem({
    required this.quantity,
    required this.price,
    required this.product,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    try {
      return OrderItem(
        quantity: json['quantity'] ?? 0,
        price: json['price'] ?? 0,
        product: Product.fromJson(json['product'] ?? {}),
      );
    } catch (e) {
      print(' Error parsing OrderItem: $e');
      print('   OrderItem JSON: $json');
      rethrow;
    }
  }
}


class OrderDetailMessage extends ChatMessage {
  final String orderId;
  final String orderCode;
  final int totalAmount;
  final String status;
  final List<OrderItem> items;

  OrderDetailMessage({
    required String type,
    required bool isBot,
    required String userId,
    required String roomId,
    required DateTime timeSent,
    required this.orderId,
    required this.orderCode,
    required this.totalAmount,
    required this.status,
    required this.items,
  }) : super(type, isBot, userId, roomId, timeSent);

  factory OrderDetailMessage.fromJson(Map<String, dynamic> json) {

    DateTime parsedTime = DateTime.now();

    try {
      if (json['createdAt'] != null) {
        parsedTime = DateTime.parse(json['createdAt']).toLocal();
      }
    } catch (e) {
      print('Error parsing createdAt in OrderDetailMessage: ${json['createdAt']} - $e');
    }


    final content = json['content'] is Map ? json['content'] : json;

    final List<OrderItem> parsedItems = (content['items'] is List) 
      ? (content['items'] as List).map((i) => OrderItem.fromJson(i as Map<String, dynamic>)).toList()
      : [];

    print(' Parsing OrderDetailMessage:');
    print('  - Content keys: ${content.keys.toList()}');
    print('  - Items is List? ${content['items'] is List}');
    print('  - Items length: ${parsedItems.length}');
    print('  - Total amount: ${(content['totalAmount'] as num?)?.toInt() ?? 0}');

    return OrderDetailMessage(
      type: json['type'] ?? 'order_detail',
      isBot: json['isBot'] == true ? true : false,
      userId: json['userId'] ?? '',
      roomId: json['roomId'] ?? '',
      timeSent: parsedTime,

      orderId: content['_id'] ?? '',
      orderCode: content['orderCode'] ?? '',
      totalAmount: (content['totalAmount'] as num?)?.toInt() ?? 0,
      status: content['status'] ?? '',
      items: parsedItems,
    );
  }

  @override
  Map<String, dynamic> toJson() {

    throw UnimplementedError();
  }
}

class ErrorMessage extends ChatMessage {
  final String message;

  ErrorMessage({
    required String type,
    required bool isBot,
    required String userId,
    required String roomId,
    required this.message,
    required DateTime timeSent,

  }) : super(type, isBot, userId, roomId, timeSent);

  factory ErrorMessage.fromJson(Map<String, dynamic> json) {

    DateTime parsedTime = DateTime.now();
    try {
      if (json['createdAt'] != null) {
        parsedTime = DateTime.parse(json['createdAt']).toLocal();
      }
    } catch (e) {
      print('Error parsing createdAt in ErrorMessage: ${json['createdAt']} - $e');
    }

    return ErrorMessage(
      type: json['type'] ?? 'error',
      message: json['message'] ?? 'An error occurred',
      isBot: json['isBot'] == true ? true : false,
      userId: json['userId'] ?? '',
      roomId: json['roomId'] ?? '',
      timeSent: parsedTime,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'message': message,
    'isBot': isBot,
    'userId': userId,
    'roomId': roomId,
    'timeSent': timeSent,

  };
}

class DepositQrMessage extends ChatMessage {
  final String message;
  final String orderUrl;
  final String transactionCode;
  final int amount;

  DepositQrMessage({
    required String type,
    required bool isBot,
    required String userId,
    required String roomId,
    required DateTime timeSent,
    required this.message,
    required this.orderUrl,
    required this.transactionCode,
    required this.amount,
  }) : super(type, isBot, userId, roomId, timeSent);

  factory DepositQrMessage.fromJson(Map<String, dynamic> json) {
    DateTime parsedTime = DateTime.now();
    try {
      if (json['createdAt'] != null) {
        parsedTime = DateTime.parse(json['createdAt']).toLocal();
      }
    } catch (e) {
      print('Error parsing createdAt in DepositQrMessage: ${json['createdAt']} - $e');
    }

    final content = json['content'] is Map<String, dynamic>
        ? json['content'] as Map<String, dynamic>
        : <String, dynamic>{};

    return DepositQrMessage(
      type: json['type'] ?? 'deposit_qr',
      isBot: json['isBot'] == true ? true : false,
      userId: json['userId'] ?? '',
      roomId: json['roomId'] ?? '',
      timeSent: parsedTime,
      message: json['message'] ?? 'Mình đã tạo QR để bạn nạp tiền.',
      orderUrl: content['order_url'] ?? '',
      transactionCode: content['transactionCode'] ?? '',
      amount: (content['amount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'isBot': isBot,
    'userId': userId,
    'roomId': roomId,
    'timeSent': timeSent,
    'message': message,
    'content': {
      'order_url': orderUrl,
      'transactionCode': transactionCode,
      'amount': amount,
    },
  };
}


/*
{
    "answer": {
        "type": "order_detail",
        "message": "Tôi đã tìm thấy thông tin đơn hàng mà bạn yêu cầu. Đây là thông tin chi tiết đơn hàng của bạn!",
        "order_detail": [
            {
                "_id": "69c542cdadf976c2baa0d046",
                "orderCode": "ORDERSKU25",
                "totalAmount": 200000,
                "status": "pending",
                "items": [
                    {
                        "quantity": 1,
                        "price": 200000,
                        "isReview": false,
                        "_id": "69c542cdadf976c2baa0d047",
                        "product": {
                            "_id": "698ef6e8ec3f8fdbea765309",
                            "userId": "697c587e90f979666276189d",
                            "slug": "meo-velved-hoang-gia-long-trang-mem-min",
                            "productCode": "PRODUCTSKU16",
                            "isHot": false,
                            "name": "Mèo Velved hoàng gia , lông trắng mềm mịn",
                            "price": 200000,
                            "media": [
                                {
                                    "source": "https://res.cloudinary.com/dtyhhlovk/image/upload/v1770976998/FoodVHU/product/mrrofgit9mk1i9h9gohz.jpg",
                                    "publicId": "FoodVHU/product/mrrofgit9mk1i9h9gohz",
                                    "type": "image",
                                    "_id": "698ef6e8ec3f8fdbea76530a"
                                }
                            ],
                            "description": [
                                "Đặc điểm nhận dạng: Mang trên mình sắc xanh xám đặc trưng của dòng dõi quý tộc, bộ lông dày mịn với mật độ sợi cao tạo nên vẻ ngoài sang trọng và đẳng cấp.",
                                "Chi tiết tỉ mỉ: Từng bộ phận từ bốn chiếc chân ngắn vững chãi cho đến chiếc đuôi dày bo tròn đều được thiết kế với tỉ lệ vàng, tạo nên một tổng thể hài hòa, bền bỉ và vô cùng cao cấp.",
                                "Thần thái: Ánh nhìn cuốn hút từ đôi mắt đồng rực rỡ không chỉ là điểm nhấn thị giác mà còn là linh hồn, tạo nên sự gần gũi và ấm áp cho không gian sống của bạn.",
                                "Cấu trúc gương mặt: Khuôn mặt tròn đầy viên mãn cùng đôi má \"bánh bao\" phúng phính, tạo nên vẻ nũng nịu đặc trưng khiến bất cứ ai cũng chỉ muốn vuốt ve và vỗ về ngay lập tức.",
                                "Trải nghiệm ôm ấp: Thân hình mũm mĩm với khung xương chắc chắn, mang lại cảm giác đầm tay và ấm áp lạ thường, tựa như đang ôm một khối bông mềm mại hay một chú mèo thật đang say giấc.",
                                "Độ bền & Vệ sinh: Chất liệu vải cao cấp không chỉ kháng khuẩn, không rụng lông mà còn giữ được form dáng hoàn hảo sau thời gian dài sử dụng, đảm bảo an toàn tuyệt đối cho sức khỏe người dùng."
                            ],
                            "gender": "male",
                            "size": "32-35 cm",
                            "viewCount": 66,
                            "averageScore": 5,
                            "numberOfReviews": "0",
                            "categories": [
                                "698d8ccd1be8af573b5e2830"
                            ],
                            "stock": 984,
                            "createdAt": "2026-02-13T10:03:20.474000",
                            "updatedAt": "2026-03-26T14:29:33.618000",
                            "__v": 0,
                            "totalRating": 5,
                            "totalReview": 1
                        }
                    }
                ]
            }
        ]
    },
    "thread_id": "69c2665a64044bf00a7c0feb",
    "debug": {
        "intent": "order_detail",
        "is_interrupted": false
    }
}
*/