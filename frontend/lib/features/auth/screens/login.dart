import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/core/storage/token_storage.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/auth/controller/auth_controller.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';
import 'package:laptrinhdidong/features/auth/widgets/button_auth.dart';
import 'package:laptrinhdidong/features/auth/widgets/content_bottom_logo.dart';
import 'package:laptrinhdidong/features/auth/widgets/logo.dart';
import 'package:laptrinhdidong/features/auth/widgets/text_form_field_auth.dart';
import 'package:laptrinhdidong/features/auth/widgets/text_prompt.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class Login extends ConsumerStatefulWidget {
  const Login({super.key});

  @override
  ConsumerState<Login> createState() => _LoginState();
}

class _LoginState extends ConsumerState<Login> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isHiddenPassword = true;
  bool _isLoadingLoginEmail = false;
  bool _isLoadingLoginGoogle = false;

  void LoginEmail() async {
    if(_isLoadingLoginEmail || _isLoadingLoginGoogle) return;
    if (_formKey.currentState!.validate()) {
      _isLoadingLoginEmail = true;
      _isLoadingLoginGoogle = true;
      if (!mounted) return;
      setState(() {});
      final result = await ref
          .read(AuthControllerProvider)
          .LoginController(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );
      if (result is LoginSuccess) {
        final accessToken = result.accessToken;
        final refreshToken = result.refreshToken;
        final user = result.user;
        _isLoadingLoginEmail = false;
        _isLoadingLoginGoogle = false;
        if (!mounted) return;
        setState(() {});
        await TokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
        ref.read(UserNotifierStateProvider.notifier).login(user);
      } else if (result is LoginFailed) {
        final message = result.message;
        _isLoadingLoginEmail = false;
        _isLoadingLoginGoogle = false;
        if (!mounted) return;
        setState(() {});

        showSnackbarCustom(context: context, text: message);
      }
      _isLoadingLoginEmail = false;
      if (!mounted) return;
      setState(() {});
    }
  }


  void LoginGoogle() async {
    if (_isLoadingLoginGoogle || _isLoadingLoginEmail) return;

    _isLoadingLoginGoogle = true;
    _isLoadingLoginEmail = true;
    if (!mounted) return;
    setState(() {});

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: '852710322255-g4tklou82sho45asujdrdj6gkcmeaifd.apps.googleusercontent.com',
        serverClientId: '852710322255-ilq86hqcr6km2h4hr6qbu8cqn8auihi1.apps.googleusercontent.com',
        scopes: ['email', 'profile'],
      );


      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {

        _isLoadingLoginGoogle = false;
        _isLoadingLoginEmail = false;
        if (!mounted) return;
        setState(() {});
        return;
      }


      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        _isLoadingLoginGoogle = false;
        _isLoadingLoginEmail = false;
        if (!mounted) return;
        setState(() {});
        showSnackbarCustom(context: context, text: 'Không thể lấy Google token');
        return;
      }


      final result = await ref
          .read(AuthControllerProvider)
          .GoogleSignInLoginController(idToken: idToken);

      if (result is LoginSuccess) {
        final accessToken = result.accessToken;
        final refreshToken = result.refreshToken;
        final user = result.user;

        _isLoadingLoginGoogle = false;
        _isLoadingLoginEmail = false;
        if (!mounted) return;
        setState(() {});

        await TokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        ref.read(UserNotifierStateProvider.notifier).login(user);


        if (!mounted) return;
        context.go('/');
      } else if (result is LoginFailed) {
        final message = result.message;
        _isLoadingLoginGoogle = false;
        _isLoadingLoginEmail = false;
        if (!mounted) return;
        setState(() {});
        showSnackbarCustom(context: context, text: message);
      }
    } catch (e) {
      print('Error in LoginGoogle: $e');
      _isLoadingLoginGoogle = false;
      _isLoadingLoginEmail = false;
      if (!mounted) return;
      setState(() {});
      showSnackbarCustom(
        context: context,
        text: 'Lỗi đăng nhập Google: ${e.toString()}',
      );
    }
  }
  @override
  void dispose() {

    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: colors.surface,
          actions: [ThemeToggle()],
        ),
        backgroundColor: colors.surface,
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Logo(),
              SizedBox(height: 20),
              ContentBottomLogo(
                title: 'Chào mừng trở lại',
                description: 'Vui lòng đăng nhập vào tài khoản của bạn',
                colors: colors,
              ),
              SizedBox(height: 25),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12),
                      TextFormFieldAuth(
                        isEmail: true,
                        controller: _emailController,
                        isPassword: false,
                        isShowInput: isHiddenPassword,
                        colors: colors,
                        error: 'Vui lòng nhập email',
                        label: 'Nhập emaiil của bạn',
                        title: 'Email',
                        icon: (Icons.person),
                      ),
                      SizedBox(height: 15),
                      TextFormFieldAuth(
                        controller: _passwordController,
                        isPassword: true,
                        isShowInput: isHiddenPassword,
                        colors: colors,
                        title: 'Mật khẩu',
                        error: 'Vui lòng nhập mật khẩu',
                        label: 'Nhập mật khẩu của bạn',
                        icon: isHiddenPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        onTap: () {
                          setState(() {
                            isHiddenPassword = !isHiddenPassword;
                          });
                        },
                      ),

                      SizedBox(height: 20),
                      Row(
                        children: [
                          Spacer(),
                          GestureDetector(
                            onTap: () {
                              context.pushNamed(GoRouteNames.forgotPassword);
                            },
                            child: Text(
                              'Quên mật khẩu',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),

                      ButtonAuth(
                        colors: colors,
                        isLoginGoogle: false,
                        title: 'Đăng nhập',
                        onTap: () async => LoginEmail(),
                        isLoading: _isLoadingLoginEmail,
                      ),
                      SizedBox(height: 20),
                      Center(
                        child: Text(
                          'Hoặc đăng nhập bằng',
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      ButtonAuth(
                        isLoading: _isLoadingLoginGoogle,
                        colors: colors,
                        isLoginGoogle: true,
                        title: 'Đăng nhập ngay với Google',
                        onTap: () async => LoginGoogle(),
                      ),
                      SizedBox(height: 20),
                      TextPrompt(
                        colors: colors,
                        title: 'Bạn chưa có tài khoản?  ',
                        description: 'Đăng kí ngay',
                        onTap: () {
                          context.pushNamed(GoRouteNames.signup);
                        },
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
