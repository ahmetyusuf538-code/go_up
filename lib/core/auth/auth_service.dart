import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._();
  factory AuthService() => _instance;
  AuthService._();

  fb.FirebaseAuth? _firebaseAuth;
  String? _localEmail;

  bool get isFirebaseAvailable {
    try {
      return fb.FirebaseAuth.instance.app != null;
    } catch (_) {
      return false;
    }
  }

  Future<void> init() async {
    if (isFirebaseAvailable) {
      _firebaseAuth = fb.FirebaseAuth.instance;
    }
    final prefs = await SharedPreferences.getInstance();
    _localEmail = prefs.getString('auth_email');
  }

  bool get isLoggedIn {
    if (_firebaseAuth != null) {
      return _firebaseAuth!.currentUser != null;
    }
    return _localEmail != null;
  }

  String? get currentEmail {
    if (_firebaseAuth != null) {
      return _firebaseAuth!.currentUser?.email;
    }
    return _localEmail;
  }

  Future<String?> register(String email, String password) async {
    if (_firebaseAuth != null) {
      final cred = await _firebaseAuth!.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user?.email;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_email', email.trim());
    _localEmail = email.trim();
    return _localEmail;
  }

  Future<String?> login(String email, String password) async {
    if (_firebaseAuth != null) {
      final cred = await _firebaseAuth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return cred.user?.email;
    }
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('auth_email');
    if (saved == email.trim()) {
      _localEmail = email.trim();
      return _localEmail;
    }
    return null;
  }

  Future<void> logout() async {
    if (_firebaseAuth != null) {
      await _firebaseAuth!.signOut();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_email');
    _localEmail = null;
  }
}
