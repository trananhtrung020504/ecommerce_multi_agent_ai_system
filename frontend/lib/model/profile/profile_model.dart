import 'package:laptrinhdidong/model/user/user_model.dart';

class ProfileModel {
  final String profileId;
  final String userId;
  final String fullName;
  final UserImage avatar;
  final DateTime dateOfBirth;

  ProfileModel({
    required this.profileId,
    required this.userId,
    required this.fullName,
    required this.avatar,
    required this.dateOfBirth,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      profileId: map['_id'],
      userId: map['userId'],
      fullName: map['fullName'],
      avatar: UserImage.fromMap(map['avatar']),
      dateOfBirth: DateTime.parse(map['dateOfBirth']),
    );
  }

  ProfileModel copyWith({
    String? fullName,
    UserImage? avatar,
    DateTime? dateOfBirth,
  }) {
    return ProfileModel(
      profileId: profileId,
      userId: userId,
      fullName: fullName ?? this.fullName,
      avatar: avatar ?? this.avatar,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    );
  }
}
