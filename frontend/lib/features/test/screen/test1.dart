import 'package:flutter/material.dart';
import 'package:laptrinhdidong/web_view_test_screen.dart';
class Test1 extends StatefulWidget {
  const Test1({super.key});

  @override
  State<Test1> createState() => _Test1State();
}

class _Test1State extends State<Test1> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WebViewTestScreen(
                  initialUri: Uri.parse('http://10.0.2.2:5000/api/user/test'),
                ),
              ),
            );
          },
          child: const Text('Open Test WebView'),
        ),
      ),
    );
  }
}
