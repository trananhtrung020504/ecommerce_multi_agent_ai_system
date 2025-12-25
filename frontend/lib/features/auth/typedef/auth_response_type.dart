/*
      Trong hệ thống Login và Signup là 2 nghiệp vụ khác nhau,
    nên mỗi nghiệp vụ có response riêng để xử lý các case đặc thù.

    Tuy nhiên, khi thành công, thì dù là login hay signup,
    luôn trả về cùng một bộ dữ liệu gồm:
      "user"
      "accessToken"
      "refreshToken"

    Vì vậy tạo một kiểu chung là AuthSuccess để gom phần dùng chung này.

    Các response thành công như LoginSuccess, SignupSuccess
      vừa thuộc nghiệp vụ riêng,
      vừa đảm bảo có đầy đủ dữ liệu chung thông qua AuthSuccess.

    2.
      Ở UI, nếu chỉ cần biết là đăng nhập thành công,
         kiểm tra result is AuthSuccess để dùng chung logic.

      Nếu cần xử lý riêng cho login hay signup,
         kiểm tra result is LoginSuccess hoặc SignupSuccess.

     Nói chung là tóm gọi lại thì
     => Extends = Cùng nhóm, Implements = Khác nhóm nhưng có chung dữ liệu
     ==> Khi cần xử lý riêng login hay signup → dùng kiểu của extends
     ==> Khi không cần phân biệt login hay signup → dùng kiểu của implements
     ==> Khi extends thì về bản chất nó là con nhưng có thể dùng như cha LoginResponse
     ===> Repo luôn  cam kết trả về một kiểu cha,nên khi sử dụng cần kiểm tra xem
     object đó đang là kiểu con nào của nó từ đó sử dụng.
     ====> LoginSuccess lại vừa extends và implements nên về bản chất là nó có 2 danh tính
     khác nhau, muốn sử dụng cái nào thì sử dụng.
     =====> 1 danh tính khi cần sử dụng chi tiết, 1 danh tính khi không cần quan tâm kết quả
     đã giải thích phía trên

     Ví dụ ở UI:
     - Khi gọi hàm Login ở repo thì sẽ sử dụng LoginSuccess hoặc LoginFailed để check
     - Khi gọi hàm Signup ở Repo thì cũng sử dụng SignupSuccess hoặc SignupFailed để check
     - Vậy trường hợp mình chưa xác định được hàm nào sẽ được gọi thì sao , lúc này implement
     sẽ có tác dụng, nó không quan tâm đó là Login hay Signup, nó chỉ biết khi gọi xong
     thì chắc chắn có AuthSuccess và AuthFailed

     -> Repo trả về 1 biến mang danh CHA,
     Nhưng object đó có thể là con và đang đội thêm 1 cái mũ khác (implements)

*/


import 'package:laptrinhdidong/model/user/user_model.dart';

sealed class AuthSuccess {
  UserModel get user;
  String get accessToken;
  String get refreshToken;
}

sealed class AuthFailed {
  String get message;
}

sealed class LoginResponse {}

class LoginSuccess extends LoginResponse implements AuthSuccess{
  final UserModel user;
  final String accessToken;
  final String refreshToken;
  LoginSuccess({required this.user, required this.accessToken, required this.refreshToken});
}

class LoginFailed extends LoginResponse implements AuthFailed{
  final String message;
  LoginFailed({required this.message});
}


sealed class SignUpResponse{}

class SignUpSuccess extends SignUpResponse implements AuthSuccess{
  final UserModel user;
  final String accessToken;
  final String refreshToken;
  final String message;
  SignUpSuccess({required this.message,required this.user,required this.accessToken,required this.refreshToken});
}

class SignUpFailed extends SignUpResponse implements AuthFailed{
  final String message;
  SignUpFailed({required this.message});
}


sealed class VerificationAccountResponse{}

class VerificationAccountSuccess extends VerificationAccountResponse{
  final String message;
  VerificationAccountSuccess({required this.message});
}

class VerificationAccountFailed extends VerificationAccountResponse{
  final String message;
  VerificationAccountFailed({required this.message});
}


sealed class CheckAuthResponse{}

class CheckAuthSuccess extends CheckAuthResponse{
  final UserModel user;
  CheckAuthSuccess({required this.user});
}

class CheckAuthFailed extends CheckAuthResponse{
  final String message;
  CheckAuthFailed({required this.message});
}

sealed class ForgotPasswordResponse{}

class ForgotPasswordSuccess extends ForgotPasswordResponse{
  final String message;
  ForgotPasswordSuccess({required this.message});
}

class ForgotPasswordFailed extends ForgotPasswordResponse {
  final String message;
  ForgotPasswordFailed({required this.message});
}


sealed class LogoutResponse{}

class LogoutSuccess extends LogoutResponse{
  final String message;
  LogoutSuccess({required this.message});
}

class LogoutFailed extends LogoutResponse{
  final String message;
  LogoutFailed({required this.message});
}