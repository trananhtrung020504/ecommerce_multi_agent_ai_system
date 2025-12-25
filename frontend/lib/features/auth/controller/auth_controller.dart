



import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/auth/repository/auth_repository.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';


final AuthControllerProvider = Provider<AuthController>((ref) {
    final repo = ref.read(AuthRepositoryProvider);
    return AuthController(repo: repo);
});

class AuthController {
  final AuthRepository repo;

  AuthController({required this.repo});



  Future<SignUpResponse> SignupWithEmailController({required String email,required String password}) {
    return repo.signupWithEmailRepository(email: email, password: password);
  }


  Future<CheckAuthResponse> CheckAuthController() {
    return repo.CheckAuthRepository();
  }

  Future<VerificationAccountResponse> VerificationAccountController({required String code}) async {
    return repo.VerifycationAccountRepository(code: code);
  }

  Future<LoginResponse> LoginController({required String email,required String password}) async {
    return repo.LoginEmailRepository(email: email, password: password);
  }

  Future<LoginResponse> GoogleSignInLoginController({required String idToken}) async {
    return repo.googleSignInLoginRepository(idToken: idToken);
  }

  Future<ForgotPasswordResponse> ForgotPasswordController({required String email}) async {
    return repo.ForgotPasswordRepository(email: email);
  }

  Future<LogoutResponse> LogoutController() async {
    return repo.logoutRepository();
  }
}