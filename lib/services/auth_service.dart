import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static AuthService get instance => _instance;

  User? _currentUser;
  User? get currentUser => _currentUser;

  Future<String> _getUsersJson() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('users_json');
    if (data == null) {
      try {
        data = await rootBundle.loadString('assets/users.json');
      } catch (_) {
        data = json.encode({'users': []});
      }
      await prefs.setString('users_json', data);
    }
    return data;
  }

  Future<List<User>> _readUsers() async {
    final content = await _getUsersJson();
    final Map<String, dynamic> doc = json.decode(content);
    final List<dynamic> items = doc['users'] ?? [];
    return items.map((e) => User.fromJson(e)).toList();
  }

  Future<void> _writeUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> doc = {'users': users.map((u) => u.toJson()).toList()};
    await prefs.setString('users_json', json.encode(doc));
  }

  Future<User> register(String email, String password) async {
    final users = await _readUsers();
    final exists = users.any((u) => u.email.toLowerCase() == email.toLowerCase());
    if (exists) throw Exception('User already exists');
    final user = User(email: email, password: password, isActive: false, expiresAt: null);
    users.add(user);
    await _writeUsers(users);
    return user;
  }

  Future<User> login(String email, String password) async {
    final users = await _readUsers();
    final match = users.firstWhere(
      (u) => u.email.toLowerCase() == email.toLowerCase() && u.password == password,
      orElse: () => throw Exception('Invalid credentials'),
    );

    // Check expiry
    if (match.expiresAt != null && DateTime.now().isAfter(match.expiresAt!)) {
      match.isActive = false;
      // save change
      await _writeUsers(users);
    }

    if (!match.isActive || match.isExpired) {
      throw Exception('Your account is inactive or expired. Contact admin.');
    }

    _currentUser = match;
    return match;
  }

  void logout() {
    _currentUser = null;
  }
}
