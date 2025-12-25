import 'package:flutter/material.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';


class ResetPassword extends StatefulWidget {
  final String token;
  const ResetPassword({super.key, required this.token});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Tạo mật khẩu',style: TextStyle(fontSize: 16,color: colors.onSurface),),
        centerTitle: true,
        actions: [
          ThemeToggle()
        ],
      ),
      body: Center(
        child: Text('Token: ${widget.token}'),
      ),
    );
  }
}
