import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_service.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

class AuthState {
  final AuthStatus status;
  final String? email;
  final String? error;

  const AuthState({this.status = AuthStatus.unknown, this.email, this.error});

  AuthState copyWith({AuthStatus? status, String? email, String? error, bool clearEmail = false}) {
    return AuthState(
      status: status ?? this.status,
      email: clearEmail ? null : (email ?? this.email),
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _auth = AuthService();

  AuthNotifier() : super(const AuthState()) {
    _init();
  }

  Future<void> _init() async {
    await _auth.init();
    state = state.copyWith(
      status: _auth.isLoggedIn ? AuthStatus.loggedIn : AuthStatus.loggedOut,
      email: _auth.currentEmail,
    );
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(error: null);
    try {
      final ok = await _auth.login(email, password);
      if (ok) {
        state = state.copyWith(status: AuthStatus.loggedIn, email: email.trim());
      } else {
        state = state.copyWith(error: 'Bu email zaten farkli bir kullaniciya ait');
      }
    } catch (e) {
      state = state.copyWith(error: 'Giris basarisiz: $e');
    }
  }

  Future<void> register(String email, String password) async {
    state = state.copyWith(error: null);
    try {
      final ok = await _auth.register(email, password);
      if (ok) {
        state = state.copyWith(status: AuthStatus.loggedIn, email: email.trim());
      } else {
        state = state.copyWith(error: 'Bu email zaten kayitli. Giris yapin.');
      }
    } catch (e) {
      state = state.copyWith(error: 'Kayit basarisiz: $e');
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    state = state.copyWith(status: AuthStatus.loggedOut, clearEmail: true, error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
