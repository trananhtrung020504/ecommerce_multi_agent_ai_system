class ImageVoucher {
  final String publicId;
  final String source;

  ImageVoucher({required this.source, required this.publicId});

  factory ImageVoucher.fromMap(Map<String,dynamic> map){
    return ImageVoucher(source: map['source'], publicId: map['publicId']);
  }

  ImageVoucher copyWith({
    String? publicId,
    String? source,
}){
    return ImageVoucher(source: source ?? this.source, publicId: publicId ?? this.publicId);
  }
}