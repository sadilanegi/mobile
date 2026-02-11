/// Storage keys for secure and shared preferences storage
class StorageKeys {
  // Secure storage keys (flutter_secure_storage)
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';

  // Shared preferences keys
  static const String isLoggedIn = 'is_logged_in';
  static const String userEmail = 'user_email';
  static const String userName = 'user_name';
  static const String rememberMe = 'remember_me';
  static const String lastLoginEmail = 'last_login_email';
}
