import 'package:laptrinhdidong/model/product/product_model.dart';

class UserCreateProduct {
  final String userId;
  final String username;

  UserCreateProduct({required this.userId, required this.username});

  factory UserCreateProduct.fromMap(Map<String, dynamic> map) {
    return UserCreateProduct(
      userId: map['_id'],
      username: (map['email'] as String).split('@').first,
    );
  }
}

class ProductItem {
  final String productId;
  final String image;
  final String name;
  final int price;
  final String gender;
  final String size;
  final UserCreateProduct createdBy;

  ProductItem({
    required this.productId,
    required this.price,
    required this.size,
    required this.name,
    required this.image,
    required this.gender,
    required this.createdBy,
  });

  factory ProductItem.fromMap(Map<String, dynamic> map) {
    return ProductItem(
      productId: map['_id'] ?? '',
      price: map['price'] ?? 0,
      size: map['size'] ?? '',
      name: map['name'] ?? '',
      image: map['media'] != null && (map['media'] as List).isNotEmpty 
          ? map['media'][0]['source'] ?? ''
          : '',
      gender: map['gender'] ?? '',
      createdBy: map['userId'] != null 
          ? UserCreateProduct.fromMap(map['userId'])
          : UserCreateProduct(userId: '', username: 'Unknown'),
    );
  }
}

class OrderItem {
  final String orderItemId;
  final int quantity;
  final int price;
  final ProductItem productItem;

  OrderItem({
    required this.orderItemId,
    required this.quantity,
    required this.price,
    required this.productItem,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      orderItemId: map['_id'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: map['price'] ?? 0,
      productItem: map['productId'] != null
          ? ProductItem.fromMap(map['productId'])
          : ProductItem(
              productId: '',
              price: 0,
              size: '',
              name: 'Unknown Product',
              image: '',
              gender: '',
              createdBy: UserCreateProduct(userId: '', username: 'Unknown'),
            ),
    );
  }
}

class OrderModel {
  final String orderId;
  final String status;
  final int totalAmount;
  final List<OrderItem> orderItems;

  OrderModel({
    required this.orderId,
    required this.status,
    required this.totalAmount,
    required this.orderItems,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['_id'] ?? '',
      status: map['status'] ?? '',
      totalAmount: map['totalAmount'] ?? 0,
      orderItems: (map['items'] as List?)?.isNotEmpty == true
          ? (map['items'] as List)
              .map((item) => OrderItem.fromMap(item ?? {}))
              .toList()
          : [],
    );
  }
}

class OrderReviewItem {
  final ProductItem product;
  final int price;
  final int quantity;
  final bool isReview;

  OrderReviewItem({
    required this.product,
    required this.price,
    required this.quantity,
    required this.isReview,
  });

  factory OrderReviewItem.fromMap(Map<String, dynamic> map) {
    return OrderReviewItem(
      product: ProductItem.fromMap(map['productId']),
      price: map['price'],
      quantity: map['quantity'],
      isReview: map['isReview'],
    );
  }

  OrderReviewItem copyWith({
    ProductItem? product,
    int? price,
    int? quantity,
    bool? isReview,
  }) {
    return OrderReviewItem(
      product: product ?? this.product,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      isReview: isReview ?? this.isReview,
    );
  }
}

class OrderReview {
  final String orderReviewId;
  final String status;
  final OrderReviewItem orderItem;

  OrderReview({
    required this.orderReviewId,
    required this.status,
    required this.orderItem,
  });

  factory OrderReview.fromMap(Map<String, dynamic> map) {
    return OrderReview(
      orderReviewId: map['_id'],
      status: map['status'],
      orderItem: map['items'],
    );
  }

  OrderReview copyWith({
    String? orderReviewId,
    String? status,
    OrderReviewItem? orderItem,
  }) {
    return OrderReview(
      orderReviewId: orderReviewId ?? this.orderReviewId,
      status: status ?? this.status,
      orderItem: orderItem ?? this.orderItem,
    );
  }
}

class OrderReviewModel {
  final List<OrderReview> orderReviews;

  factory OrderReviewModel.fromMap(Map<String, dynamic> map) {
    return OrderReviewModel(
      orderReviews: (map['orders'] as List)
          .map((order) => OrderReview.fromMap(order))
          .toList(),
    );
  }

  OrderReviewModel({required this.orderReviews});

  OrderReviewModel copyWith({List<OrderReview>? orderReviews}) {
    return OrderReviewModel(orderReviews: orderReviews ?? this.orderReviews);
  }
}
