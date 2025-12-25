import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

/*

| Thuộc tính                                              | Giá trị                 |
| ------------------------------------------------------- | ----------------------- |
| `uri.scheme`                                            | `laptrinhdidong`        |
| `uri.host`                                              | `auth`                  |
| `uri.path`                                              | `/verify/<email>`       |
| `uri.pathSegments`                                      | `['verify', '<email>']` |
| `uri.queryParameters['isNavigationFromForgotPassword']` | `'true'`                |


WebView KHÔNG điều hướng app
WebView CHỈ trả kết quả
Điều hướng được xử lý ở nơi MỞ WebView

➡️ TẤT CẢ flow đều pop() WebView
➡️ KHÔNG go / push / pushNamed bên trong WebView
 */
class DepositWebView extends StatefulWidget {
  final Uri initialUri;
  final Uint8List bodyBytes;
  const DepositWebView({super.key, required this.initialUri, required this.bodyBytes});

  @override
  State<DepositWebView> createState() => _DepositWebViewState();
}

class _DepositWebViewState extends State<DepositWebView> {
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

              if (uri.host == 'wallet'){
                if(uri.pathSegments.isEmpty){
                 Navigator.of(context).pop({
                   'status' : "error",
                   'message': "Đường dẫn bị lỗi",
                   'uri': uri
                 });

                 return NavigationDecision.prevent;
                }

                final userId = uri.pathSegments[0];
                Navigator.of(context).pop({
                  'status':'success',
                  "userId":userId
                });
              }

              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(widget.initialUri,method: LoadRequestMethod.post,headers: {
        'Content-Type': 'application/json'
      },body: widget.bodyBytes);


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
