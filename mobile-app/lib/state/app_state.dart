import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_client.dart';

class AppState extends ChangeNotifier {
  static const _kBaseUrl = 'server_url';
  static const _kToken = 'auth_token';
  static const _kUserName = 'user_name';
  static const _kUserEmail = 'user_email';

  bool _loaded = false;
  String _baseUrl = '';
  String? _token;
  String _userName = '';
  String _userEmail = '';

  bool get loaded => _loaded;
  String get baseUrl => _baseUrl;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  String get userName => _userName;
  String get userEmail => _userEmail;

  ApiClient get api => ApiClient(baseUrl: _baseUrl, token: _token);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_kBaseUrl) ?? '';
    _token = prefs.getString(_kToken);
    _userName = prefs.getString(_kUserName) ?? '';
    _userEmail = prefs.getString(_kUserEmail) ?? '';
    _loaded = true;
    notifyListeners();
  }

  Future<void> saveServerUrl(String url) async {
    _baseUrl = ApiClient.normalizeBaseUrl(url);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kBaseUrl, _baseUrl);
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
