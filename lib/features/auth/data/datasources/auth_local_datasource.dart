import 'package:shared_preferences/shared_preferences.dart';
import 'package:tomoboshi/core/errors/exceptions.dart';
import 'package:tomoboshi/core/storage/secure_storage_service.dart';
import 'package:tomoboshi/core/storage/storage_keys.dart';
import 'package:tomoboshi/features/auth/data/models/user_model.dart';

/// Local data source for authentication-related local storage
class AuthLocalDataSource {
  final SecureStorageService secureStorage;
  final SharedPreferences sharedPreferences;

  AuthLocalDataSource({
    required this.secureStorage,
    required this.sharedPreferences,
  });

  /// Save authentication tokens
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    try {
      await secureStorage.saveAccessToken(accessToken);
      if (refreshToken != null) {
        await secureStorage.saveRefreshToken(refreshToken);
      }
      await sharedPreferences.setBool(StorageKeys.isLoggedIn, true);
    } catch (e) {
      throw CacheException(message: 'Failed to save tokens: ${e.toString()}');
    }
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    try {
      return await secureStorage.getAccessToken();
    } catch (e) {
      throw CacheException(
        message: 'Failed to get access token: ${e.toString()}',
      );
    }
  }

  /// Save user data locally
  Future<void> saveUser(UserModel user) async {
    try {
      await sharedPreferences.setString(StorageKeys.userEmail, user.email);
      await sharedPreferences.setString(StorageKeys.userName, user.name);
      await secureStorage.saveUserId(user.id);
    } catch (e) {
      throw CacheException(
        message: 'Failed to save user data: ${e.toString()}',
      );
    }
  }

  /// Get saved user data
  Future<UserModel?> getUser() async {
    try {
      final userId = await secureStorage.getUserId();
      final email = sharedPreferences.getString(StorageKeys.userEmail);
      final name = sharedPreferences.getString(StorageKeys.userName);

      if (userId != null && email != null && name != null) {
        return UserModel(id: userId, email: email, name: name);
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get user data: ${e.toString()}');
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final hasToken = await secureStorage.hasAccessToken();
      final isLogged =
          sharedPreferences.getBool(StorageKeys.isLoggedIn) ?? false;
      return hasToken && isLogged;
    } catch (e) {
      return false;
    }
  }

  /// Clear all authentication data
  Future<void> clearAuthData() async {
    try {
      await secureStorage.clearAll();
      await sharedPreferences.setBool(StorageKeys.isLoggedIn, false);
      await sharedPreferences.remove(StorageKeys.userEmail);
      await sharedPreferences.remove(StorageKeys.userName);
    } catch (e) {
      throw CacheException(
        message: 'Failed to clear auth data: ${e.toString()}',
      );
    }
  }

  /// Save last login email (for convenience)
  Future<void> saveLastLoginEmail(String email) async {
    try {
      await sharedPreferences.setString(StorageKeys.lastLoginEmail, email);
    } catch (e) {
      // Non-critical, fail silently
      print('Failed to save last login email: $e');
    }
  }

  /// Get last login email
  String? getLastLoginEmail() {
    return sharedPreferences.getString(StorageKeys.lastLoginEmail);
  }

  /// Save remember me preference
  Future<void> setRememberMe(bool value) async {
    await sharedPreferences.setBool(StorageKeys.rememberMe, value);
  }

  /// Get remember me preference
  bool getRememberMe() {
    return sharedPreferences.getBool(StorageKeys.rememberMe) ?? false;
  }
}
