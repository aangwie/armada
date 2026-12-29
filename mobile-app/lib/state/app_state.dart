import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../services/api_client.dart';

class AppState extends ChangeNotifier {
  static const _kToken = 'auth_token';
  static const _kUserName = 'user_name';
  static const _kUserEmail = 'user_email';

  bool _loaded = false;
  String? _token;
  String _userName = '';
  String _userEmail = '';

  bool get loaded => _loaded;

  /// Alamat server tetap; tidak dapat diubah dari aplikasi.
  String get baseUrl => kBaseUrl;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  String get userName => _userName;
  String get userEmail => _userEmail;

  ApiClient get api => ApiClient(baseUrl: baseUrl, token: _token);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    // Hapus alamat server lama yang mungkin pernah tersimpan di perangkat.
    await prefs.remove('server_url');
    _token = prefs.getString(_kToken);
    _userName = prefs.getString(_kUserName) ?? '';
    _userEmail = prefs.getString(_kUserEmail) ?? '';
    _loaded = true;
    notifyListeners();
  }

  Future<void> saveSession({
    required String token,
    required String name,
    required String email,
  }) async {
    _token = token;
    _userName = name;
    _userEmail = email;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kUserName, name);
    await prefs.setString(_kUserEmail, email);
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _userName = '';
    _userEmail = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUserName);
    await prefs.remove(_kUserEmail);
    notifyListeners();
  }
}
