import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';
import 'package:laptrinhdidong/model/user/user_model.dart';

final AuthRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.read(DioClientProvider);
  return AuthRepository(dio: dio);
});

class AuthRepository {
  final Dio dio;

  AuthRepository({required this.dio});

  Future<SignUpResponse> signupWithEmailRepository({
    required String email,
    required String password,
  }) async {
    try {
      print('Signup Email ở Repository đã được gọi');

      final res = await dio.post(
        '/user/signup',
        data: {"email": email, 'password': password},
      );

      final resData = res.data;



      final checkCondition =
          res.statusCode == 200 &&
              resData['user'] is Map<String, dynamic> &&
              resData['message'] is String &&
              resData['accessToken'] is String &&
              resData['refreshToken'] is String;

      if (checkCondition) {
        print('Response trả về khi truy cập vào data $resData');

        final user = UserModel.fromMap(resData['user']);
        final message = resData['message'];
        final accessToken = resData['accessToken'];
        final refreshToken = resData['refreshToken'];
        return SignUpSuccess(
          user: user,
          message: message,
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }

      return SignUpFailed(
        message: 'Không nhận đuợc tin nhắn từ backend trả về',
      );
    } on DioException catch (e) {
      print('Lỗi xảy ra ở DIO trong SignupWithEmail $e');

      final resData = e.response?.data;


      if (resData is Map<String, dynamic> && resData['message'] != null) {
        final message = resData['message'];
        return SignUpFailed(message: message);
      } else {
        return SignUpFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackStrace) {
      print('Lỗi ở SignupWithEmail (Không phải lỗi DIO)');
      print('Runtimetype: ${e.runtimeType}');
      print('Chi tiết lỗi: $e');
      print('Stacktrace: $stackStrace');
      return SignUpFailed(message: 'Đã xảy ra lỗi không mong muốn');
    }
  }

  Future<CheckAuthResponse> CheckAuthRepository() async {
    try {


      final res = await dio.get('/user/check-auth');

      final resData = res.data;

      final checkCondition =
          res.statusCode == 200 && resData['user'] is Map<String, dynamic>;

      if (checkCondition) {
        final user = UserModel.fromMap(resData['user']);
        return CheckAuthSuccess(user: user);
      }

      return CheckAuthFailed(message: 'JSON sai định dạng');
    } on DioException catch (e, stackStrace) {
      print('Lỗi Dio');
      print('Chi tiết lỗi: $e');
      print('Runtime Type: ${e.runtimeType}');
      print('StackStrace: $stackStrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        final message = resData['message'];
        return CheckAuthFailed(message: message);
      } else {
        return CheckAuthFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackStrace) {
      print('Lỗi Khi CheckAuthRepo');
      print('Không phải Lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('Runtime Type: ${e.runtimeType}');
      print('StackTrace: $stackStrace');
      return CheckAuthFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<VerificationAccountResponse> VerifycationAccountRepository({
    required String code,
  }) async {
    try {
      final res = await dio.post('/user/verification', data: {'code': code});

      final resData = res.data;

      final isCheckCondition =
          res.statusCode == 200 &&
              resData is Map<String, dynamic> &&
              resData['message'] != null;

      print('IsCheckCondition: $isCheckCondition');
      print("Statuscode: ${res.statusCode}");
      print('Resdata: $resData');
      if (isCheckCondition) {
        final message = resData['message'];
        return VerificationAccountSuccess(message: message);
      }

      return VerificationAccountFailed(message: 'JSON trả về sai định dạng');
    } on DioException catch (e, stackStrace) {
      print('Lỗi khi xác thực Mail');
      print('Lỗi ở Dio');
      print('StackTrace: $stackStrace');
      print('RuntimeType: ${e.runtimeType}');
      print('Cho tiết lỗi: $e');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        final message = resData['message'];
        return VerificationAccountFailed(message: message);
      } else {
        return VerificationAccountFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackStrace) {
      print('Lỗi Khi xác thực Mail');
      print('Không phải lỗi Dio');
      print('StackTrace: $stackStrace');
      print('RuntimeType: ${e.runtimeType}');
      print('Chi tiết lỗi: $e}');
      return VerificationAccountFailed(
        message: 'Đã xảy ra lỗi không mong muốn',
      );
    }
  }


  Future<LoginResponse> LoginEmailRepository(
      {required String email, required String password}) async {
    try {
      final res = await dio.post('/user/login-email', data: {
        "email": email,
        "password": password
      });

      final resData = res.data;

      print('Data khi login: $resData');

      final checkToken = resData['accessToken'] != null
                          && resData['refreshToken'] != null;

      final isCheckCondition = res.statusCode == 200 
          && resData is Map<String, dynamic> 
          && resData['user'] is Map<String, dynamic> 
          && checkToken;

      if(isCheckCondition){
        print('Check Condition Login :$isCheckCondition');
        final user = UserModel.fromMap(resData['user']);
        final accessToken = resData['accessToken'];
        final refreshToken = resData['refreshToken'];
        return LoginSuccess(user: user, accessToken: accessToken, refreshToken: refreshToken );
      }

      return LoginFailed(message: 'Login Failed: Dữ liệu trả về sai định dạng');

    } on DioException catch (e, stackStrace) {
      print('Lỗi Khi Login-Email');
      print('Lỗi ở Dio');
      print('Chi tiết lỗi: $e');
      print('RuntimeType: ${e}');
      print('Stacktrace: $stackStrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        final message = resData['message'];
        return LoginFailed(message: message);
      } else {
        return LoginFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackTrace) {
      print('Lỗi Khi Login-Email');
      print('Không phải lỗi Dio');
      print('Chi tiết lỗi: $e');
      print('RuntimeType: ${e}');
      print('Stacktrace: $stackTrace');
      return LoginFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<ForgotPasswordResponse> ForgotPasswordRepository ({required String email}) async  {
    try{
      final res = await dio.post('/user/forgot-password',data: {
        'email': email
      });

      final resData = res.data;
      final checkCondition = res.statusCode == 200 && resData is Map<String,dynamic> && resData['message'] != null;
      print('Check Condition Forgot-Password: $checkCondition');
      if(checkCondition){
        final message = resData['message'];
        return ForgotPasswordSuccess(message: message);
      }


      return ForgotPasswordFailed(message: 'Dữ liệu trả về không đúng định dạng');
    } on DioException catch(e,stackStrace){
      print('Lỗi ở Forgot-Password, lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('Runtime Type: ${e.runtimeType}');
      print('StackTrace: $stackStrace');
      final resData = e.response?.data;
      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message = resData['message'];
        return ForgotPasswordFailed(message: message);
      }else {
        return ForgotPasswordFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e,stackStrace){
      print('Lỗi ở Forgot-Password, Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('Runtime Type: ${e.runtimeType}');
      print('StackTrace: $stackStrace');
      return ForgotPasswordFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<LoginResponse> googleSignInLoginRepository({required String idToken}) async {
    try {
      print('Google Sign-In Login ở Repository đã được gọi');

      final res = await dio.post(
        '/user/auth-google-token',
        data: {"idToken": idToken},
      );

      final resData = res.data;

      print('Response từ Backend: $resData');

      final checkCondition = res.statusCode == 200 &&
          resData is Map<String, dynamic> &&
          resData['user'] is Map<String, dynamic> &&
          resData['accessToken'] is String &&
          resData['refreshToken'] is String;

      if (checkCondition) {
        print('Google Sign-In Success');
        final user = UserModel.fromMap(resData['user']);
        final accessToken = resData['accessToken'];
        final refreshToken = resData['refreshToken'];
        return LoginSuccess(
          user: user,
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }

      return LoginFailed(
        message: 'Google Sign-In Failed: Dữ liệu trả về sai định dạng',
      );
    } on DioException catch (e, stackTrace) {
      print('Lỗi Khi Google Sign-In Login');
      print('Lỗi ở Dio');
      print('Chi tiết lỗi: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('Stacktrace: $stackTrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        final message = resData['message'];
        return LoginFailed(message: message);
      } else {
        return LoginFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackTrace) {
      print('Lỗi Khi Google Sign-In Login');
      print('Không phải lỗi Dio');
      print('Chi tiết lỗi: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('Stacktrace: $stackTrace');
      return LoginFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<LogoutResponse> logoutRepository() async {
    try {
      print('Logout ở Repository đã được gọi');

      final res = await dio.post('/user/logout');

      final resData = res.data;

      print('Response từ Backend: $resData');

      final checkCondition = res.statusCode == 200 &&
          resData is Map<String, dynamic> &&
          resData['message'] is String;

      if (checkCondition) {
        print('Logout Success');
        final message = resData['message'];
        return LogoutSuccess(message: message);
      }

      return LogoutFailed(
        message: 'Logout failed: Dữ liệu trả về sai định dạng',
      );
    } on DioException catch (e, stackTrace) {
      print('Lỗi Khi Logout');
      print('Lỗi ở Dio');
      print('Chi tiết lỗi: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('Stacktrace: $stackTrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        final message = resData['message'];
        return LogoutFailed(message: message);
      } else {
        return LogoutFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackTrace) {
      print('Lỗi Khi Logout');
      print('Không phải lỗi Dio');
      print('Chi tiết lỗi: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('Stacktrace: $stackTrace');
      return LogoutFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }
}

