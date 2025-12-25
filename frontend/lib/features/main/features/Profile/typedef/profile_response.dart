import 'package:laptrinhdidong/model/profile/profile_model.dart';

sealed class GetUserProfileResponse{}

class GetUserProfileSuccess extends GetUserProfileResponse{
  final ProfileModel userProfile;

  GetUserProfileSuccess({required this.userProfile});
}

class GetUserProfileFailed extends GetUserProfileResponse{
  final String message;

  GetUserProfileFailed({required this.message});
}