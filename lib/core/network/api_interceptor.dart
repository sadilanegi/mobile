import 'package:dio/dio.dart';
import 'package:tomoboshi/core/storage/secure_storage_service.dart';

/// API Interceptor for handling authentication tokens
class ApiInterceptor extends Interceptor {
  final Dio dio;
  final SecureStorageService secureStorage;

  ApiInterceptor({required this.dio, required this.secureStorage});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip token injection for login/register endpoints
    if (options.path.contains('/auth/login') ||
        options.path.contains('/auth/register')) {
      return handler.next(options);
    }

    // Add access token to headers
    final accessToken = await secureStorage.getAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized errors (token expired)
    if (err.response?.statusCode == 401) {
      // Try to refresh token
      final refreshToken = await secureStorage.getRefreshToken();

      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          // Attempt token refresh
          final response = await dio.post(
            '/auth/refresh',
            data: {'refreshToken': refreshToken},
            options: Options(
              headers: {'Authorization': 'Bearer $refreshToken'},
            ),
          );

          if (response.statusCode == 200) {
            // Save new tokens
            final newAccessToken = response.data['data']['accessToken'];
            final newRefreshToken = response.data['data']['refreshToken'];

            await secureStorage.saveAccessToken(newAccessToken);
            if (newRefreshToken != null) {
              await secureStorage.saveRefreshToken(newRefreshToken);
            }

            // Retry the original request with new token
            final retryOptions = err.requestOptions;
            retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';

            final retryResponse = await dio.fetch(retryOptions);
            return handler.resolve(retryResponse);
          }
        } catch (e) {
          // Refresh failed, clear tokens and propagate error
          await secureStorage.clearAll();
          return handler.next(err);
        }
      }
    }

    return handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // You can modify responses here if needed
    return handler.next(response);
  }
}
