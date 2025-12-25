class ProductReview {
  final String id;
  final String userId;
  final String userEmail;
  final String userName;
  final String userImageUrl;
  final int rating;
  final String title;
  final String comment;
  final DateTime createdAt;

  ProductReview({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.userImageUrl,
    required this.rating,
    required this.title,
    required this.comment,
    required this.createdAt,
  });

  factory ProductReview.fromMap(Map<String, dynamic> map) {
    final userImageData = map['userImage'];
    String? imageUrl;
    if (userImageData != null && userImageData is Map<String, dynamic>) {
      imageUrl = userImageData['url'] as String?;
    }

    return ProductReview(
      id: (map['_id'] ?? '') as String,
      userId: (map['userId'] ?? '') as String,
      userEmail: (map['userEmail'] ?? 'Unknown User') as String,
      userName: (map['userName'] ?? 'Unknown') as String,
      userImageUrl: imageUrl ?? 'https://res.cloudinary.com/dtyhhlovk/image/upload/v1767552272/default_avatar_fllgjv.webp',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      title: (map['title'] ?? '') as String,
      comment: (map['comment'] ?? '') as String,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  ProductReview copyWith({
    String? id,
    String? userId,
    String? userEmail,
    String? userName,
    String? userImageUrl,
    int? rating,
    String? title,
    String? comment,
    DateTime? createdAt,
  }) {
    return ProductReview(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      userImageUrl: userImageUrl ?? this.userImageUrl,
      rating: rating ?? this.rating,
      title: title ?? this.title,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ProductReviewsResponse {
  final List<ProductReview> reviews;
  final int total;

  ProductReviewsResponse({
    required this.reviews,
    required this.total,
  });

  factory ProductReviewsResponse.fromMap(Map<String, dynamic> map) {
    final reviewsList = map['reviews'] as List?;

    return ProductReviewsResponse(
      reviews: reviewsList != null
          ? List<ProductReview>.from(
              reviewsList.map((item) {
                if (item is Map<String, dynamic>) {
                  return ProductReview.fromMap(item);
                }
                return null;
              }).whereType<ProductReview>()
            )
          : [],
      total: (map['total'] as num?)?.toInt() ?? 0,
    );
  }
}
