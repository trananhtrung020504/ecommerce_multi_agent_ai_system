import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:laptrinhdidong/core/storage/token_storage.dart';
import 'package:laptrinhdidong/core/config/app_config.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';

class DioClient {
  final Dio _dio;
  final Dio _dioRefresh;
  final Ref ref;

  DioClient(this.ref)
    : _dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.mobileApiUrl,  
          headers: {
            "Content-Type": "application/json",
            "ngrok-skip-browser-warning": "true",  
          },
        ),
      ),
      _dioRefresh = Dio(
        BaseOptions(
          baseUrl: AppConfig.mobileApiUrl, 
          headers: {
            "Content-Type": "application/json",
            "ngrok-skip-browser-warning": "true",  
          },
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (opts, handler) async {
          final token = await TokenStorage.getAccessToken();

          opts.headers['ngrok-skip-browser-warning'] = 'true';

          if (token != null) {
            print('Đã gắn AccessToken');
            opts.headers['authorization'] = 'Bearer $token';
          }
          return handler.next(opts);
        },
        onError: (DioException error, handler) async {
          final response = error.response;
          final isTokenExpired =
              response?.statusCode == 401 &&
              response?.data?['message'] == 'TokenExpiredError';

          if (!isTokenExpired)
            return handler.next(
              error,
            ); 

          try {
            final refreshToken = await TokenStorage.getRefreshToken();
            if (refreshToken == null) return handler.next(error);

            final refreshRes = await _dioRefresh.post(
              '/user/refresh-token',
              data: {'refreshToken': refreshToken},
            );

            final newAccessToken = refreshRes.data['accessToken'];
            final newRefreshToken = refreshRes.data['refreshToken'];

            await TokenStorage.saveTokens(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
            );

            final options = error.requestOptions;
            options.headers['authorization'] = 'Bearer $newAccessToken';

            final clonedRequest = await _dio.fetch(options);
            return handler.resolve(clonedRequest);
          } catch (e) {
            final refreshError = (e is DioException)
                ? e.response?.data['message']
                : null;
            if (refreshError == 'TokenExpiredError' ||
                refreshError == 'RefreshTokenExpiredError') {
              ref.read(UserNotifierStateProvider.notifier).logout();
            }
            return handler.next(
              error,
            ); 
          }
        },
      ),
    );
  }

  Dio get instance => _dio;
}

final DioClientProvider = Provider<Dio>((ref) {
  final client = DioClient(ref);
  return client.instance;
});
