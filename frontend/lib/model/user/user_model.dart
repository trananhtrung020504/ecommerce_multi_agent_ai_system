class UserImage {
  final String publicId;
  final String url;

  UserImage({required this.publicId,required this.url});

  factory UserImage.fromMap(Map<String,dynamic> map){
    return UserImage(publicId: map['publicId'], url: map['url']);
  }


  UserImage copyWith({
    String? publicId,
    String? url
}){
    return UserImage(publicId: publicId ?? this.publicId, url: url ?? this.url);
  }
}

class UserModel {
  final String id;
  final String email;
  final String role;
  final String messageBlock;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastLogin;
  final bool emailVerified;
  final bool isBlock;
  final String fullName;
  final UserImage userImage;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.messageBlock,
    required this.updatedAt,
    required this.createdAt,
    required this.emailVerified,
    required this.isBlock,
    required this.lastLogin,
    required this.fullName,
    required this.userImage
  });

  UserModel copyWith({
    String? id,
    String? email,
    String? role,
    String? messageBlock,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    bool? emailVerified,
    bool? isBlock,
    String? fullName,
    UserImage? userImage,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      messageBlock: messageBlock ?? this.messageBlock,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      emailVerified: emailVerified ?? this.emailVerified,
      isBlock: isBlock ?? this.isBlock,
      lastLogin: lastLogin ?? this.lastLogin,
      fullName: fullName ?? this.fullName,
      userImage: userImage ?? this.userImage

    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map){
    return UserModel(id: map['_id'] ?? '',
        email: map['email'] ?? '',
        role: map['role'] ?? "",
        messageBlock: map['messageBlock'] ?? '',
        updatedAt: map['updatedAt'] != null
            ? DateTime.parse(map['updatedAt'])
            : DateTime.now(),
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'])
            : DateTime.now(),
        emailVerified: map['emailVerified'] ?? false,
        isBlock: map['isBlock'] ?? false,
        fullName: map['fullName'] ?? 'Lỗi tên',
        userImage: UserImage.fromMap(map['avatar'] ?? {"publicId": "abc","url":"abc"}),
        lastLogin: map['lastLogin'] != null
            ? DateTime.parse(map['lastLogin'])
            : DateTime.now());
  }
}
