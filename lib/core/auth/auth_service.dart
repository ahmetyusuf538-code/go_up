import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._();
  factory AuthService() => _instance;
  AuthService._();

  static const _emailKey = 'auth_email';
  static const _passKey = 'auth_pass';
  static const _onboardingKey = 'onboarding_done';

  String? _email;
  bool _initialized = false;

  bool get isLoggedIn => _email != null;
  String? get currentEmail => _email;

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    _email = prefs.getString(_emailKey);
    _initialized = true;
  }

  Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<void> setOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  Future<bool> register(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_emailKey);
    if (existing != null && existing != email) return false;
    await prefs.setString(_emailKey, email.trim());
    await prefs.setString(_passKey, password);
    _email = email.trim();
    return true;
  }

  Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_emailKey);
    final savedPass = prefs.getString(_passKey);
    if (savedEmail == email.trim() && savedPass == password) {
      _email = email.trim();
      return true;
    }
    if (savedEmail == null) {
      return await register(email, password);
    }
    return false;
  }

  Future<void> logout() async {
    _email = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_passKey);
    await prefs.remove(_onboardingKey);
  }
}
