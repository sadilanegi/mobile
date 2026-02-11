import 'package:tomoboshi/features/auth/data/models/user_model.dart';

/// Authentication status enum
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// Authentication state class
class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({required this.status, this.user, this.errorMessage});

  // Initial state
  const AuthState.initial()
    : status = AuthStatus.initial,
      user = null,
      errorMessage = null;

  // Loading state
  const AuthState.loading()
    : status = AuthStatus.loading,
      user = null,
      errorMessage = null;

  // Authenticated state
  const AuthState.authenticated(this.user)
    : status = AuthStatus.authenticated,
      errorMessage = null;

  // Unauthenticated state
  const AuthState.unauthenticated()
    : status = AuthStatus.unauthenticated,
      user = null,
      errorMessage = null;

  // Error state
  const AuthState.error(this.errorMessage)
    : status = AuthStatus.error,
      user = null;

  // Copy with
  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  // Convenience getters
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;
  bool get isLoading => status == AuthStatus.loading;
  bool get isError => status == AuthStatus.error;
  bool get isInitial => status == AuthStatus.initial;
}
