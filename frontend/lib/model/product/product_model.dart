import 'package:laptrinhdidong/model/category/category_model.dart';
import 'package:laptrinhdidong/model/user/user_model.dart';

class ProductImage {
  final String publicId;
  final String source;
  final String type;

  ProductImage({
    required this.publicId,
    required this.source,
    required this.type,
  });

  factory ProductImage.fromJson(Map<String, dynamic> map) {
    return ProductImage(
      publicId: map['publicId'] ?? '1_abbfst',
      source: map['source'] ?? 'https://res.cloudinary.com/dtyhhlovk/image/upload/v1771037346/1_abbfst.jpg',
      type: map['type'] ?? 'image',
    );
  }

  ProductImage copyWith({String? publicId, String? source, String? type}) {
    return ProductImage(
      publicId: publicId ?? this.publicId,
      source: source ?? this.source,
      type: type ?? this.type,
    );
  }
}

class Product {
  final String productId;
  final UserModel? user;
  final String slug;
  final String productCode;
  final bool isHot;
  final String name;
  final int price;
  final List<ProductImage> media;
  final List<String> descriptions;
  final String gender;
  final String size;
  final int viewCount;
  final double averageScore;
  final int stock;
  final List<CategoryModel> categories;

  Product({
    required this.user,
    required this.slug,
    required this.productCode,
    required this.isHot,
    required this.name,
    required this.price,
    required this.media,
    required this.descriptions,
    required this.gender,
    required this.viewCount,
    required this.averageScore,
    required this.size,
    required this.stock,
    required this.categories,
    required this.productId,
  });

  factory Product.fromJson(Map<String, dynamic> map) {

    List<CategoryModel> parseCategories() {
      try {
        if (map['categories'] is! List) {
          return [];
        }
        return (map['categories'] as List)
            .where((e) => e != null && e is Map<String, dynamic>)
            .map((category) => CategoryModel.fromJson(category as Map<String, dynamic>))
            .toList();
      } catch (e) {
        print('Error parsing categories: $e');
        return [];
      }
    }


    double parseAverageScore() {
      try {
        final score = map['averageScore'];
        if (score == null) return 0.0;
        if (score is double) return score;
        if (score is int) return score.toDouble();
        if (score is String) return double.tryParse(score) ?? 0.0;
        return 0.0;
      } catch (e) {
        print('Error parsing averageScore: $e');
        return 0.0;
      }
    }

    return Product(
      productId: map['_id'] ?? "Lỗi ID",
      user: map['profile'] != null ? UserModel.fromMap(map['profile']) : null,
      slug: map['slug'] ?? 'null',
      productCode: map['productCode'] ?? 'xxx-null',
      isHot: map['isHot'] ?? false,
      name: map['name'] ?? 'Lỗi tên',
      price: map['price'] ?? 0,
      media: (map['media'] is List)
          ? (map['media'] as List)
                .where((m) => m != null)
                .map((m) => ProductImage.fromJson(m))
                .toList()
          : [],
      descriptions: (map['description'] is List) ? List<String>.from(map['description'] ?? []) : [],
      gender: map['gender'] ?? 'unknown',
      viewCount: (map['viewCount'] is int) ? map['viewCount'] : 0,
      averageScore: parseAverageScore(),
      size: map['size'] ?? 'unknown',
      stock: (map['stock'] is int) ? map['stock'] : 0,
      categories: parseCategories(),
    );
  }

  Product copyWith({
    String? productId,
    String? slug,
    String? productCode,
    bool? isHot,
    String? name,
    int? price,
    List<ProductImage>? media,
    List<String>? descriptions,
    String? gender,
    int? viewCount,
    double? averageScore,
    String? size,
    int? stock,
    List<CategoryModel>? categories,
    UserModel? user,
  }) {
    return Product(
      productId: productId ?? this.productId,
      user: user ?? this.user,
      slug: slug ?? this.slug,
      productCode: productCode ?? this.productCode,
      isHot: isHot ?? this.isHot,
      name: name ?? this.name,
      price: price ?? this.price,
      descriptions: descriptions ?? this.descriptions,
      gender: gender ?? this.gender,
      viewCount: viewCount ?? this.viewCount,
      averageScore: averageScore ?? this.averageScore,
      size: size ?? this.size,
      stock: stock ?? this.stock,
      categories: categories ?? this.categories,
      media: media ?? this.media,
    );
  }
}
