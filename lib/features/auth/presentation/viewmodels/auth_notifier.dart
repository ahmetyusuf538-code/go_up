import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_service.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

class AuthState {
  final AuthStatus status;
  final String? error;

  const AuthState({this.status = AuthStatus.unknown, this.error});

  AuthState copyWith({AuthStatus? status, String? error}) {
    return AuthState(
      status: status ?? this.status,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier() : _authService = AuthService(), super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await _authService.init();
    state = state.copyWith(
      status: _authService.isLoggedIn ? AuthStatus.loggedIn : AuthStatus.loggedOut,
    );
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(error: null);
    try {
      final result = await _authService.login(email, password);
      if (result != null) {
        state = state.copyWith(status: AuthStatus.loggedIn);
      } else {
        state = state.copyWith(error: 'Email veya sifre hatali');
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> register(String email, String password) async {
    state = state.copyWith(error: null);
    try {
      final result = await _authService.register(email, password);
      if (result != null) {
        state = state.copyWith(status: AuthStatus.loggedIn);
      } else {
        state = state.copyWith(error: 'Kayit basarisiz');
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = state.copyWith(status: AuthStatus.loggedOut);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
