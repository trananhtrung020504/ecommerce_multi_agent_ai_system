
class CategoryImage {
  final String publicId;
  final String source;
  CategoryImage({required this.publicId,required this.source});

  factory CategoryImage.fromJson(Map<String,dynamic> map){
    return CategoryImage(publicId: map['publicId'], source: map['source']);
  }

  CategoryImage copyWith({
    String? publicId,
    String? source,
}){
    return CategoryImage(publicId: publicId ?? this.publicId, source: source ?? this.source);
  }
}

class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final CategoryImage image;

  CategoryModel({required this.id,required this.name, required this.slug,required this.image});

  factory CategoryModel.fromJson(Map<String,dynamic> map) {
    return CategoryModel(id: map['_id'] ?? "Lỗi ID", name: map['name'] ?? "Lỗi tên thể loại", slug: map['slug'] ?? "Lỗi slug thể loại", image: CategoryImage.fromJson(map['image']));
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? slug,
    CategoryImage? image
}){
    return CategoryModel(id: id ?? this.id, name: name ?? this.name, slug: slug ?? this.slug, image: image ?? this.image);
  }
}