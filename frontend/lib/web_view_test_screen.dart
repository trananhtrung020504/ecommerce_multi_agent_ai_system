import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/*

 Thuộc tính                                               Giá trị                 
 `uri.scheme`                                             `laptrinhdidong`        
 `uri.host`                                               `auth`                  
 `uri.path`                                               `/verify/<email>`       
 `uri.pathSegments`                                       `['verify', '<email>']` 
 `uri.queryParameters['isNavigationFromForgotPassword']`  `'true'`                

Hỗ trợ các deeplink:
- /verify/<email> - Forgot password reset
- /payment - Payment callback

WebView KHÔNG điều hướng app
WebView CHỈ trả kết quả
Điều hướng được xử lý ở nơi MỞ WebView

TẤT CẢ flow đều pop() WebView
 KHÔNG go / push / pushNamed bên trong WebView
 */
class WebViewTestScreen extends StatefulWidget {
  final Uri initialUri;
  final String? code;
  final String? email;
  const WebViewTestScreen({super.key, required this.initialUri,this.code = '',this.email = ''});

  @override
  State<WebViewTestScreen> createState() => _WebViewTestScreenState();
}

class _WebViewTestScreenState extends State<WebViewTestScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();




    final params = const PlatformWebViewControllerCreationParams();



    controller = WebViewController.fromPlatformCreationParams(params)

      ..setJavaScriptMode(JavaScriptMode.unrestricted)



      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            print('Request Url: ${request.url}');
            if (request.url.startsWith("laptrinhdidong://")) {
              final uri = Uri.parse(request.url);
              if (uri.host == 'auth' && uri.path.startsWith('/verify')) {


                final status = uri.queryParameters['status'];
                final token = uri.queryParameters['token'] ?? 'Token Null';

                if (status == null) {
                  Navigator.of(context).pop({
                    'status': 'error',
                    'message': 'Đã có lỗi không mong muốn xảy ra',
                  });
                  return NavigationDecision.prevent;
                }

                if (status == 'success') {
                  Navigator.of(context).pop({'status': status,'token':token});
                } else {
                  final message = uri.queryParameters['message'];
                  Navigator.of(
                    context,
                  ).pop({'status': status, 'message': message});
                }
              }

              if(uri.host == 'payment'){
                final success = uri.queryParameters['success'];
                final transactionId = uri.queryParameters['transactionId'];
                final balanceAfter = uri.queryParameters['balanceAfter'];
                Navigator.of(context).pop({
                  "success": success,
                  "transactionId": transactionId,
                  "balanceAfter": balanceAfter
                });
              }

              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..setUserAgent("Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Mobile Safari/537.36")
      ..loadRequest(widget.initialUri);



    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WebView Test')),
      body: WebViewWidget(controller: controller),
    );
  }
}
