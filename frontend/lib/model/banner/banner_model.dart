
class BannerModel {
  final String id;
  final String type;
  final BannerMedia media;


  BannerModel({required this.id,required this.type, required this.media});


  factory BannerModel.fromMap(Map<String,dynamic> map){
    return BannerModel(id: map['_id'], type: map['type'], media: BannerMedia.fromMap(map['media']));
  }

  BannerModel copyWith ({
    String? id,
    String? type,
    BannerMedia? media
}){
    return BannerModel(id: id ?? this.id, type: type ?? this.type, media: media ?? this.media);
  }
}

class BannerMedia {
  final String publicId;
  final String url;

  BannerMedia({required this.url,required this.publicId});


  factory BannerMedia.fromMap(Map<String,dynamic> map) {
    return BannerMedia(url: map['url'], publicId: map['publicId']);
  }

  BannerMedia copyWith({
    String? publicId,
    String? url
}) {
    return BannerMedia(url: url ?? this.url, publicId: publicId ?? this.publicId);
  }
}