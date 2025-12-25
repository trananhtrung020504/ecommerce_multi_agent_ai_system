import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/features/auth/controller/auth_controller.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';
import 'package:laptrinhdidong/features/auth/widgets/button_auth.dart';
import 'package:laptrinhdidong/features/auth/widgets/text_form_field_auth.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class ForgotPassword extends ConsumerStatefulWidget {
  const ForgotPassword({super.key});

  @override
  ConsumerState<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends ConsumerState<ForgotPassword> {
  bool _isLoadingSendVerifycation = false;
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();


  void _navigateToVerify() async {
    if(_isLoadingSendVerifycation) return;

    if (_formKey.currentState!.validate()) {
      _isLoadingSendVerifycation = true;
      if(!mounted) return;
      setState(() {

      });

      final email = _controller.text.trim();
      final result = await ref
          .read(AuthControllerProvider)
          .ForgotPasswordController(email: email);

      if (!mounted) return;
      if (result is ForgotPasswordSuccess) {
        _isLoadingSendVerifycation = false;
        setState(() {

        });
        showSnackbarCustom(context: context, text: result.message);
        context.pushNamed(
          GoRouteNames.verify,
          pathParameters: {'email': email},
          queryParameters: {'isNavigateFromForgotPassword': 'true'},
        );
      }else if(result is ForgotPasswordFailed) {
        _isLoadingSendVerifycation = false;
        setState(() {

        });
        showSnackbarCustom(context: context, text: result.message);
      }
    }
  }

  @override
  void dispose() {

    _controller.dispose();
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
            'Quên mật khẩu',
            style: TextStyle(fontSize: 16, color: colors.onSurface),
          ),
          actions: [ThemeToggle()],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40),
              Text(
                'Quên mật khẩu',
                style: TextStyle(fontSize: 20, color: colors.onSurface),
              ),
              SizedBox(height: 6),
              Text(
                'Vui lòng nhập Email để nhận mã xác minh',
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
              ),
              SizedBox(height: 24),
              Form(
                key: _formKey,
                child: TextFormFieldAuth(
                  controller: _controller,
                  isPassword: false,
                  isShowInput: true,
                  colors: colors,
                  error: 'Vui lòng nhập email',
                  label: 'Email',
                  icon: Icons.person,
                  title: 'Nhập Email của bạn',
                  isEmail: true,
                ),
              ),
              SizedBox(height: 24),
              ButtonAuth(
                colors: colors,
                isLoginGoogle: false,
                title: 'Gửi',
                onTap: _navigateToVerify,
                isLoading: _isLoadingSendVerifycation,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
