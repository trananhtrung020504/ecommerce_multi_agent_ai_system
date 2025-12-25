import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/core/storage/token_storage.dart';
import 'package:laptrinhdidong/features/auth/controller/auth_controller.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';
import 'package:laptrinhdidong/features/auth/widgets/button_auth.dart';
import 'package:laptrinhdidong/features/auth/widgets/content_bottom_logo.dart';
import 'package:laptrinhdidong/features/auth/widgets/logo.dart';
import 'package:laptrinhdidong/features/auth/widgets/text_form_field_auth.dart';
import 'package:laptrinhdidong/features/auth/widgets/text_prompt.dart';

class Signup extends ConsumerStatefulWidget {
  const Signup({super.key});

  @override
  ConsumerState<Signup> createState() => _SignupState();
}

class _SignupState extends ConsumerState<Signup> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _returnPassword = TextEditingController();
  bool isHiddenPassword = true;
  bool isHiddenReturnPassword = true;
  bool _isLoadingSignup = false;

  void signup() async {
    if(_isLoadingSignup) return;

    if (_formKey.currentState!.validate()) {
      _isLoadingSignup = true;
      if(!mounted) return;
      setState(() {

      });

      final result = await ref
          .read(AuthControllerProvider)
          .SignupWithEmailController(
            email: _emailController.text,
            password: _passwordController.text,
          );

      if(result is SignUpSuccess){
        final accessToken = result.accessToken;
        final refreshToken = result.refreshToken;
        final user = result.user;

        _isLoadingSignup = false;
        if(!mounted) return;
        setState(() {

        });
        await TokenStorage.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
        ref.read(UserNotifierStateProvider.notifier).login(user);
      } else if(result is SignUpFailed){
        final message = result.message;
        _isLoadingSignup = false;
        if(!mounted) return;
        setState(() {

        });
        showSnackbarCustom(context: context, text: message);
      }
      _isLoadingSignup = false;
      if(!mounted) return;
      setState(() {

      });
    }


  }

  @override
  void dispose() {

    _emailController.dispose();
    _passwordController.dispose();
    _returnPassword.dispose();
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
          title: Text(
            'Quay trở lại trang đăng nhập',
            style: TextStyle(fontSize: 13),
          ),
          centerTitle: false,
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
              Logo(),
              SizedBox(height: 20),
              ContentBottomLogo(
                title: 'Tạo tài khoản mới',
                description: 'Gia nhập cộng đồng yêu động vật có chân',
                colors: colors,
              ),
              SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                      SizedBox(height: 10),
                      TextFormFieldAuth(
                        controller: _passwordController,
                        isPassword: true,
                        isShowInput: isHiddenPassword,
                        colors: colors,
                        title: 'Mật khẩu',
                        error: 'Vui lòng nhập mật khẩu',
                        label: 'Tạo mật khẩu',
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
                      TextFormFieldAuth(
                        controller: _returnPassword,
                        isPassword: true,
                        isShowInput: isHiddenReturnPassword,
                        colors: colors,
                        title: 'Nhập lại mật khẩu',
                        error: 'Mật khẩu nhập lại chưa đúng',
                        label: 'Nhập lại mật khẩu',
                        isReturnPassword: true,
                        checkMatch: _passwordController,
                        icon: isHiddenPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        onTap: () {
                          setState(() {
                            isHiddenReturnPassword = !isHiddenReturnPassword;
                          });
                        },
                      ),

                      SizedBox(height: 20),

                      ButtonAuth(
                        colors: colors,
                        isLoginGoogle: false,
                        title: 'Đăng kí',
                        onTap: () async => signup(),
                        isLoading: _isLoadingSignup,
                      ),
                      SizedBox(height: 15),
                      Center(
                        child: Text(
                          'Hoặc đăng nhập bằng',
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      SizedBox(height: 15),
                      ButtonAuth(
                        isLoading: false,
                        colors: colors,
                        isLoginGoogle: true,
                        title: 'Đăng nhập ngay với Google',
                        onTap: () {},
                      ),
                      SizedBox(height: 20),
                      TextPrompt(
                        colors: colors,
                        title: 'Bạn đã có tài khoản?  ',
                        description: 'Đăng nhập ngay',
                        onTap: () {
                          context.pop();
                        },
                      ),
                      SizedBox(height: 40),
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
