

class ReviewCreatorInfo {
  final String userId;
  final String email;

  ReviewCreatorInfo({required this.userId, required this.email});

  factory ReviewCreatorInfo.fromMap(Map<String, dynamic> map) {
    return ReviewCreatorInfo(
      userId: map['userId'] ?? '',
      email: map['email'] ?? '',
    );
  }
}

class ReviewInfo {
  final String reviewerName;
  final int rating;
  final String title;
  final String comment;
  final DateTime createdAt;

  ReviewInfo({
    required this.reviewerName,
    required this.rating,
    required this.title,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewInfo.fromMap(Map<String, dynamic> map) {
    return ReviewInfo(
      reviewerName: map['reviewerName'] ?? 'Unknown',
      rating: map['rating'] ?? 0,
      title: map['title'] ?? '',
      comment: map['comment'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toString()),
    );
  }
}

class ReviewProductInfo {
  final String name;
  final List<Map<String, dynamic>> media;
  final int price;
  final String size;
  final String gender;

  ReviewProductInfo({
    required this.name,
    required this.media,
    required this.price,
    required this.size,
    required this.gender,
  });

  factory ReviewProductInfo.fromMap(Map<String, dynamic> map) {
    return ReviewProductInfo(
      name: map['name'] ?? '',
      media: List<Map<String, dynamic>>.from(map['media'] ?? []),
      price: map['price'] ?? 0,
      size: map['size'] ?? '',
      gender: map['gender'] ?? '',
    );
  }

  String? get firstMediaUrl {
    if (media.isEmpty) return null;
    return media[0]['source'] as String?;
  }
}

class OrderForReviewItem {
  final String productId;
  final String orderId;
  final String orderCode;
  final String status;
  final bool isReviewed;
  final ReviewProductInfo productInfo;
  final ReviewCreatorInfo? creatorInfo;
  final ReviewInfo? reviewInfo;
  final DateTime createdAt;

  OrderForReviewItem({
    required this.productId,
    required this.orderId,
    required this.orderCode,
    required this.status,
    required this.isReviewed,
    required this.productInfo,
    required this.createdAt,
    this.creatorInfo,
    this.reviewInfo,
  });

  factory OrderForReviewItem.fromMap(Map<String, dynamic> map) {

    String productId = '';
    if (map['productId'] != null) {
      productId = map['productId'].toString();
    } else if (map['product'] != null && map['product']['_id'] != null) {
      productId = map['product']['_id'].toString();
    }

    String orderId = '';
    if (map['_id'] != null) {
      orderId = map['_id'].toString();
    }


    bool isReviewed = false;
    if (map['review'] != null) {
      isReviewed = true;
    } else if (map['items'] != null && map['items'] is Map) {
      isReviewed = map['items']['isReview'] ?? false;
    }

    return OrderForReviewItem(
      productId: productId,
      orderId: orderId,
      orderCode: map['orderCode'] ?? '',
      status: map['status'] ?? '',
      isReviewed: isReviewed,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'].toString())
          : DateTime.now(),
      productInfo: ReviewProductInfo.fromMap(map['product'] ?? map['productInfo'] ?? {}),
      creatorInfo: map['creatorInfo'] != null
          ? ReviewCreatorInfo.fromMap(map['creatorInfo'])
          : null,
      reviewInfo: map['review'] != null
          ? ReviewInfo.fromMap(map['review'])
          : null,
    );
  }

  bool get canReview {
    return status == 'delivered' && !isReviewed;
  }

  OrderForReviewItem copyWith({
    String? productId,
    String? orderId,
    String? orderCode,
    String? status,
    bool? isReviewed,
    ReviewProductInfo? productInfo,
    ReviewCreatorInfo? creatorInfo,
    ReviewInfo? reviewInfo,
    DateTime? createdAt,
  }) {
    return OrderForReviewItem(
      productId: productId ?? this.productId,
      orderId: orderId ?? this.orderId,
      orderCode: orderCode ?? this.orderCode,
      status: status ?? this.status,
      isReviewed: isReviewed ?? this.isReviewed,
      createdAt: createdAt ?? this.createdAt,
      productInfo: productInfo ?? this.productInfo,
      creatorInfo: creatorInfo ?? this.creatorInfo,
      reviewInfo: reviewInfo ?? this.reviewInfo,
    );
  }
}

class OrderForReviewModel {
  final List<OrderForReviewItem> orders;

  OrderForReviewModel({required this.orders});

  factory OrderForReviewModel.fromMap(Map<String, dynamic> map) {
    return OrderForReviewModel(
      orders: (map['orders'] as List? ?? [])
          .map((item) => OrderForReviewItem.fromMap(item))
          .toList(),
    );
  }

  OrderForReviewModel copyWith({List<OrderForReviewItem>? orders}) {
    return OrderForReviewModel(orders: orders ?? this.orders);
  }
}


class ReviewSubmitModel {
  final String productId;
  final String orderId;
  final int rating;
  final String comment;

  ReviewSubmitModel({
    required this.productId,
    required this.orderId,
    required this.rating,
    required this.comment,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'orderId': orderId,
      'rating': rating,
      'comment': comment,
    };
  }
}


class CancelOrderRequestModel {
  final String orderId;

  CancelOrderRequestModel({required this.orderId});

  Map<String, dynamic> toMap() {
    return {'orderId': orderId};
  }
}
