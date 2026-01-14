import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _kLoggedIn = 'logged_in';

  // Username & password yang diizinkan
  static const String _allowedUsername = 'rama';
  static const String _allowedPassword = '12345678';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kLoggedIn) ?? false;
  }

  // Hanya bisa login jika sesuai username & password di atas
  // Jika kosong -> lempar error
  // Jika salah -> lempar error
  static Future<void> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();

    final u = username.trim();
    final p = password.trim();

    if (u.isEmpty || p.isEmpty) {
      await prefs.setBool(_kLoggedIn, false);
      throw Exception('Username / Password wajib diisi');
    }

    final ok = (u == _allowedUsername && p == _allowedPassword);
    if (!ok) {
      await prefs.setBool(_kLoggedIn, false);
      throw Exception('Username / Password salah');
    }

    await prefs.setBool(_kLoggedIn, true);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kLoggedIn);
  }
}
