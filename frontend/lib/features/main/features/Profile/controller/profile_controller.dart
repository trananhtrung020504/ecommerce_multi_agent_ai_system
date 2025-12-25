



import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Profile/repository/profile_repository.dart';
import 'package:laptrinhdidong/features/main/features/Profile/typedef/profile_response.dart';

final ProfileControllerProvider = Provider((ref){
  final repo = ref.read(ProfileRepositoryProvider);
  return ProfileController(repo: repo);
});

final GetUserProfileControllerFutureProvider = FutureProvider((ref) {
  final controller = ref.read(ProfileControllerProvider);
  return controller.getUserProfileController();
});

class ProfileController {
  final ProfileRepository repo;

  ProfileController({required this.repo});

  Future<GetUserProfileResponse> getUserProfileController(){
    return repo.getUserProfileRepository();
  }
}