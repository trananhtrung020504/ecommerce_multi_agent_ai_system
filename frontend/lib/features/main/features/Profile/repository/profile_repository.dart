

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/Profile/typedef/profile_response.dart';
import 'package:laptrinhdidong/model/profile/profile_model.dart';


final ProfileRepositoryProvider = Provider((ref) {
  final dio = ref.read(DioClientProvider);

  return ProfileRepository(dio: dio);
});


class ProfileRepository {
  final Dio dio;


  ProfileRepository({required this.dio});

  Future<GetUserProfileResponse> getUserProfileRepository () async {
    try{
      final res = await dio.get('/user/profile');

      final resData = res.data;

      print('Get User-Profile ở Profile-Repository: Data ->  $resData');

      final checkCondition = res.statusCode == 200 && resData['profile'] is Map<String,dynamic> ;

      if(checkCondition) {
        final profile = ProfileModel.fromMap(resData['profile']);
        return GetUserProfileSuccess(userProfile: profile);
      }


      return GetUserProfileFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi Get User-Profile ở Profile-Repository:');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      final resData = e.response?.data;

      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message = resData['message'];
        return GetUserProfileFailed(message: message);
      }
      return GetUserProfileFailed(message: 'Lỗi kết nối hoặc máy chủ');

    } catch (e,stackTrace) {
      print('Lỗi khi Get User-Profile ở Profile-Repository:');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetUserProfileFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

}