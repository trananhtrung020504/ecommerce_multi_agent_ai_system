class ShippingModel {
  final String shippingId;
  final String title;
  final String subTitle;
  final int price;
  final String slug;
  final bool isActive;

  ShippingModel({
    required this.shippingId,
    required this.title,
    required this.subTitle,
    required this.price,
    required this.isActive,
    required this.slug,
  });

  factory ShippingModel.fromMap(Map<String, dynamic> map) {
    return ShippingModel(
      shippingId: map['_id'],
      title: map['title'],
      subTitle: map['subTitle'],
      price: map['price'],
      isActive: map['isActive'],
      slug: map['slug'],
    );
  }

  ShippingModel copyWith({
    String? shippingId,
    String? title,
    String? subTitle,
    int? price,
    String? slug,
    bool? isActive,
  }) {
    return ShippingModel(
      shippingId: shippingId ?? this.shippingId,
      title: title ?? this.title,
      subTitle: subTitle ?? this.subTitle,
      price: price ?? this.price,
      isActive: isActive ?? this.isActive,
      slug: slug ?? this.slug,
    );
  }
}
