import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tomoboshi/core/network/dio_client.dart';
import 'package:tomoboshi/core/storage/secure_storage_service.dart';
import 'package:tomoboshi/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:tomoboshi/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:tomoboshi/features/auth/data/repositories/auth_repository.dart';
import 'package:tomoboshi/features/auth/presentation/providers/auth_state.dart';

/// Secure storage service provider
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Shared preferences provider - overridden in main.dart
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'SharedPreferences must be initialized in main.dart',
  );
});

/// Dio client provider
final dioClientProvider = Provider<DioClient>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return DioClient(secureStorage: secureStorage);
});

/// Auth remote data source provider
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return AuthRemoteDataSource(dioClient: dioClient);
});

/// Auth local data source provider
final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  final sharedPreferences = ref.watch(sharedPreferencesProvider);

  return AuthLocalDataSource(
    secureStorage: secureStorage,
    sharedPreferences: sharedPreferences,
  );
});

/// Auth repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  final localDataSource = ref.watch(authLocalDataSourceProvider);

  return AuthRepository(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );
});

/// Auth state notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository) : super(const AuthState.initial()) {
    checkAuthStatus();
  }

  /// Check authentication status on app start
  Future<void> checkAuthStatus() async {
    try {
      state = const AuthState.loading();

      final result = await _authRepository.checkAuthStatus();

      if (result.isSuccess) {
        final isLoggedIn = result.data ?? false;

        if (isLoggedIn) {
          // User is logged in, get user data
          final userResult = await _authRepository.getCurrentUser();
          if (userResult.isSuccess && userResult.data != null) {
            state = AuthState.authenticated(userResult.data!);
          } else {
            state = const AuthState.unauthenticated();
          }
        } else {
          state = const AuthState.unauthenticated();
        }
      } else {
        state = const AuthState.unauthenticated();
      }
    } catch (e) {
      // Log error and set to unauthenticated state
      print('Error checking auth status: $e');
      state = const AuthState.unauthenticated();
    }
  }

  /// Login
  Future<bool> login({required String email, required String password}) async {
    state = const AuthState.loading();

    final result = await _authRepository.login(
      email: email,
      password: password,
    );

    if (result.isSuccess && result.data != null) {
      state = AuthState.authenticated(result.data!);
      return true;
    } else {
      state = AuthState.error(
        result.failure?.message ?? 'Login failed. Please try again.',
      );
      return false;
    }
  }

  /// Signup
  Future<bool> signup({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    state = const AuthState.loading();

    final result = await _authRepository.signup(
      email: email,
      password: password,
      name: name,
      phone: phone,
    );

    if (result.isSuccess && result.data != null) {
      state = AuthState.authenticated(result.data!);
      return true;
    } else {
      state = AuthState.error(
        result.failure?.message ?? 'Signup failed. Please try again.',
      );
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    state = const AuthState.loading();
    await _authRepository.logout();
    state = const AuthState.unauthenticated();
  }

  /// Clear error
  void clearError() {
    if (state.isError) {
      state = const AuthState.unauthenticated();
    }
  }

  /// Get last login email
  String? getLastLoginEmail() {
    return _authRepository.getLastLoginEmail();
  }

  /// Get remember me
  bool getRememberMe() {
    return _authRepository.getRememberMe();
  }

  /// Set remember me
  Future<void> setRememberMe(bool value) async {
    await _authRepository.setRememberMe(value);
  }
}

/// Auth state provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthNotifier(authRepository);
});
