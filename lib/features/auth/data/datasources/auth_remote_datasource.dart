import 'package:dio/dio.dart';
import 'package:tomoboshi/core/constants/api_constants.dart';
import 'package:tomoboshi/core/errors/exceptions.dart';
import 'package:tomoboshi/core/network/dio_client.dart';
import 'package:tomoboshi/features/auth/data/models/auth_response_model.dart';
import 'package:tomoboshi/features/auth/data/models/login_request_model.dart';
import 'package:tomoboshi/features/auth/data/models/signup_request_model.dart';

/// Remote data source for authentication API calls
class AuthRemoteDataSource {
  final DioClient dioClient;

  AuthRemoteDataSource({required this.dioClient});

  /// Login with email and password
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final loginRequest = LoginRequestModel(email: email, password: password);

      final response = await dioClient.post(
        ApiConstants.login,
        data: loginRequest.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AuthResponseModel.fromJson(response.data);
      } else {
        throw ServerException(
          message:
              _getErrorMessage(response.data) != 'An unknown error occurred'
              ? _getErrorMessage(response.data)
              : 'Login failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
        );
      }

      if (e.response != null) {
        final errorMessage = _getErrorMessage(e.response?.data);

        throw ServerException(
          message: errorMessage,
          statusCode: e.response?.statusCode,
        );
      }

      throw NetworkException(
        message: 'Network error. Please check your internet connection.',
      );
    } catch (e) {
      throw ServerException(
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  /// Register new user
  Future<AuthResponseModel> signup({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      final signupRequest = SignupRequestModel(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );

      final response = await dioClient.post(
        ApiConstants.register,
        data: signupRequest.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AuthResponseModel.fromJson(response.data);
      } else {
        throw ServerException(
          message:
              _getErrorMessage(response.data) != 'An unknown error occurred'
              ? _getErrorMessage(response.data)
              : 'Signup failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
        );
      }

      if (e.response != null) {
        final errorMessage = _getErrorMessage(e.response?.data);

        throw ServerException(
          message: errorMessage,
          statusCode: e.response?.statusCode,
        );
      }

      throw NetworkException(
        message: 'Network error. Please check your internet connection.',
      );
    } catch (e) {
      throw ServerException(
        message: 'An unexpected error occurred: ${e.toString()}',
      );
    }
  }

  /// Helper method to extract error message from response data
  String _getErrorMessage(dynamic data) {
    if (data == null) return 'An unknown error occurred';

    try {
      if (data is Map) {
        // Direct string keys
        if (data['message'] is String) return data['message'];
        if (data['error'] is String) return data['error'];
        if (data['detail'] is String) return data['detail'];

        // Nested 'error' object (e.g. {"error": {"message": "..."}})
        if (data['error'] is Map) {
          final errorMap = data['error'] as Map;
          if (errorMap['message'] is String) return errorMap['message'];
          if (errorMap['detail'] is String) return errorMap['detail'];
          // Fallback to first string value in error map
          for (var value in errorMap.values) {
            if (value is String) return value;
          }
        }

        // Nested 'message' object
        if (data['message'] is Map) {
          final messageMap = data['message'] as Map;
          if (messageMap.isNotEmpty) {
            // Fallback to first string value
            for (var value in messageMap.values) {
              if (value is String) return value;
              if (value is List && value.isNotEmpty)
                return value.first.toString();
            }
          }
        }

        // Just take the first value if it's a simple map like {"field": ["error"]}
        if (data.values.isNotEmpty) {
          for (var value in data.values) {
            if (value is List && value.isNotEmpty)
              return value.first.toString();
            if (value is String) return value;
          }
        }
      } else if (data is String) {
        return data;
      }
    } catch (_) {
      // Fallback
    }

    return 'An error occurred. Please try again.';
  }

  /// Logout (if backend requires)
  Future<void> logout() async {
    try {
      await dioClient.post(ApiConstants.logout);
    } catch (e) {
      // Logout can fail silently
      print('Logout API call failed: $e');
    }
  }
}
