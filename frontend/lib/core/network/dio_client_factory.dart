import 'package:dio/dio.dart';
import 'package:laptrinhdidong/core/config/app_config.dart';


class DioClientFactory {
  static Dio createNodeApiDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.nodeApiUrl,  
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',  
        },
        connectTimeout: Duration(seconds: AppConfig.connectionTimeout),
        receiveTimeout: Duration(seconds: AppConfig.receiveTimeout),
      ),
    );
  }


  static Dio createPythonDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.pythonBackendUrl,
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',  
        },
        connectTimeout: Duration(seconds: AppConfig.connectionTimeout),
        receiveTimeout: Duration(seconds: AppConfig.receiveTimeout),
      ),
    );
  }


  static Dio createCustomDio(String baseUrl) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',  
        },
        connectTimeout: Duration(seconds: AppConfig.connectionTimeout),
        receiveTimeout: Duration(seconds: AppConfig.receiveTimeout),
      ),
    );
  }
}
