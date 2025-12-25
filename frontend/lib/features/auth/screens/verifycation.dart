import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/features/auth/controller/auth_controller.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/auth/typedef/auth_response_type.dart';
import 'package:laptrinhdidong/features/auth/widgets/button_auth.dart';
import 'package:laptrinhdidong/features/auth/widgets/text_form_field_auth.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:laptrinhdidong/utils/utils.dart';
import 'package:laptrinhdidong/web_view_test_screen.dart';

class Verifycation extends ConsumerStatefulWidget {
  final String email;
  final bool isNavigateFromForgotPassword;
  final String error;
  final bool status;

  const Verifycation({
    super.key,
    required this.email,
    required this.isNavigateFromForgotPassword,
    this.error = '',
    this.status = false
  });

  @override
  ConsumerState<Verifycation> createState() => _VerifycationState();
}

class _VerifycationState extends ConsumerState<Verifycation> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoadingVerification = false;
  final List<FocusNode> _focusControllers = List.generate(
    5,
    (_) => FocusNode(),
  );
  final List<TextEditingController> _controllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  String errString = '';


  void _verifyCode() async {
    if (_isLoadingVerification) return;


    final isFull = _controllers.every(
      (controller) => controller.text.isNotEmpty,
    );

    if (!isFull) {
      errString = 'Vui lòng nhập mã xác nhận';
      if (!mounted) return;
      setState(() {});
      return;
    }

    setState(() {
      errString = '';
      _isLoadingVerification = true;
    });

    final codes = _controllers
        .map((controller) => controller.text.trim())
        .join('');


    if(widget.isNavigateFromForgotPassword){
      await _verifyCodeForgotPassword(codes);
    }else {
      await _verifyCodeEmail(codes);
    }

  }

  Future<void> _verifyCodeEmail (codes) async {
    final result = await ref.read(AuthControllerProvider).VerificationAccountController(code: codes);

    if(result is VerificationAccountSuccess){

      ref.read(UserNotifierStateProvider.notifier).logout();
    }else if (result is VerificationAccountFailed){
      _isLoadingVerification = false;
      if(!mounted) return;
      setState(() {

      });
      showSnackbarCustom(context: context, text: result.message);
    }
  }

  Future<void> _verifyCodeForgotPassword (codes) async {
    final uri =   Uri.parse('https://48aeddcdb0c7.ngrok-free.app/api/user/verify/forgot-password').replace(
        queryParameters: {
          'code': codes,
          'email': widget.email
        }
    );
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) {
        return WebViewTestScreen
          (
            initialUri: uri,
        );
      })
    );

    final status = result['status'];

    if(status == 'success'){
      final token = result['token'];
      if(!mounted) return;
      context.pushReplacementNamed(GoRouteNames.resetPassword,queryParameters: {
        'token': token
      });
    }

    if(status == 'error'){
      final message = result['message'] ?? "Không lấy được lỗi trả về";
      _isLoadingVerification = false;
      if(!mounted) return;
      setState(() {
      });
      showSnackbarCustom(context: context, text: message);
    }


  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text('Trang xác nhận', style: TextStyle(fontSize: 17)),
          centerTitle: true,
          actions: [
            ThemeToggle(),
            Padding(
              padding: EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () {
                  ref.read(UserNotifierStateProvider.notifier).logout();
                },
                child: Icon(Icons.logout, color: colors.onSurface),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          SizedBox(height: 40),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.asset(
                              'assets/logo.jpg',
                              fit: BoxFit.cover,
                              width: 150,
                              height: 150,
                            ),
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Nhập mã xác nhận',
                            style: TextStyle(
                              fontSize: 22,
                              color: colors.onSurface,
                            ),
                          ),
                          SizedBox(height: 30),
                          Text(
                            'Mã xác nhận đã được gửi tới',
                            style: TextStyle(
                              fontSize: 16,
                              color: colors.onSurface,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            widget.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          SizedBox(height: 40),
                          SizedBox(
                            height: 58,
                            child: Row(
                              children: List.generate(5, (idx) {
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: TextField(
                                      onChanged: (value) {
                                        if (value.length > 1) {

                                          _controllers[idx].text =
                                              value.characters.last;

                                          _controllers[idx].selection =
                                              const TextSelection.collapsed(
                                                offset: 1,
                                              );
                                        }
                                        if (value.isNotEmpty && idx < 4) {
                                          _focusControllers[idx + 1]
                                              .requestFocus();
                                        }

                                        if (value.isEmpty && idx > 0) {
                                          _focusControllers[idx - 1]
                                              .requestFocus();
                                        }
                                      },

                                      focusNode: _focusControllers[idx],
                                      cursorColor: colors.onSurface,
                                      cursorErrorColor: colors.onSurface,
                                      controller: _controllers[idx],
                                      inputFormatters: [
                                        FilteringTextInputFormatter.deny(
                                          RegExp(r'\s'),
                                        ),
                                      ],
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: colors.onSurface,
                                      ),
                                      decoration: InputDecoration(
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color(0xFFC7C7C7),
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color(0xFFC7C7C7),
                                          ),
                                        ),
                                        errorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color(0xFFC7C7C7),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color(0xFFC7C7C7),
                                          ),
                                        ),
                                        focusedErrorBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                          borderSide: BorderSide(
                                            color: const Color(0xFFC7C7C7),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          SizedBox(height: 10),
                          if (errString.isNotEmpty)
                            Text(
                              errString,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.onError,
                              ),
                            ),
                          SizedBox(height: 50),
                          ButtonAuth(
                            colors: colors,
                            isLoginGoogle: false,
                            title: 'Xác nhận',
                            onTap: () async => _verifyCode(),
                            isLoading: _isLoadingVerification,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
