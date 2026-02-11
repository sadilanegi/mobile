import 'package:tomoboshi/core/errors/exceptions.dart';
import 'package:tomoboshi/core/errors/failures.dart';
import 'package:tomoboshi/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:tomoboshi/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:tomoboshi/features/auth/data/models/user_model.dart';

/// Result type for repository operations
class AuthResult<T> {
  final T? data;
  final Failure? failure;

  AuthResult.success(this.data) : failure = null;
  AuthResult.failure(this.failure) : data = null;

  bool get isSuccess => data != null;
  bool get isFailure => failure != null;
}

/// Authentication repository implementation
class AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepository({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  /// Login with email and password
  Future<AuthResult<UserModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Call login API
      final authResponse = await remoteDataSource.login(
        email: email,
        password: password,
      );

      // Save tokens
      await localDataSource.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );

      // Save user data
      await localDataSource.saveUser(authResponse.user);

      // Save last login email
      await localDataSource.saveLastLoginEmail(email);

      return AuthResult.success(authResponse.user);
    } on ServerException catch (e) {
      return AuthResult.failure(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return AuthResult.failure(NetworkFailure(message: e.message));
    } on CacheException catch (e) {
      return AuthResult.failure(CacheFailure(message: e.message));
    } catch (e) {
      return AuthResult.failure(
        ServerFailure(message: 'An unexpected error occurred: ${e.toString()}'),
      );
    }
  }

  /// Sign up new user
  Future<AuthResult<UserModel>> signup({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      // Call signup API
      final authResponse = await remoteDataSource.signup(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );

      // Save tokens
      await localDataSource.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );

      // Save user data
      await localDataSource.saveUser(authResponse.user);

      return AuthResult.success(authResponse.user);
    } on ServerException catch (e) {
      return AuthResult.failure(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return AuthResult.failure(NetworkFailure(message: e.message));
    } on CacheException catch (e) {
      return AuthResult.failure(CacheFailure(message: e.message));
    } catch (e) {
      return AuthResult.failure(
        ServerFailure(message: 'An unexpected error occurred: ${e.toString()}'),
      );
    }
  }

  /// Logout user
  Future<AuthResult<void>> logout() async {
    try {
      // Call logout API (if needed)
      await remoteDataSource.logout();

      // Clear local data
      await localDataSource.clearAuthData();

      return AuthResult.success(null);
    } catch (e) {
      // Even if API fails, clear local data
      try {
        await localDataSource.clearAuthData();
      } catch (_) {}

      return AuthResult.failure(
        ServerFailure(message: 'Logout completed with errors'),
      );
    }
  }

  /// Check if user is authenticated
  Future<AuthResult<bool>> checkAuthStatus() async {
    try {
      final isLoggedIn = await localDataSource.isLoggedIn();
      return AuthResult.success(isLoggedIn);
    } catch (e) {
      return AuthResult.success(false);
    }
  }

  /// Get current user
  Future<AuthResult<UserModel?>> getCurrentUser() async {
    try {
      final user = await localDataSource.getUser();
      return AuthResult.success(user);
    } on CacheException catch (e) {
      return AuthResult.failure(CacheFailure(message: e.message));
    } catch (e) {
      return AuthResult.failure(
        CacheFailure(message: 'Failed to get user: ${e.toString()}'),
      );
    }
  }

  /// Get last login email
  String? getLastLoginEmail() {
    return localDataSource.getLastLoginEmail();
  }

  /// Get remember me preference
  bool getRememberMe() {
    return localDataSource.getRememberMe();
  }

  /// Set remember me preference
  Future<void> setRememberMe(bool value) async {
    await localDataSource.setRememberMe(value);
  }
}
