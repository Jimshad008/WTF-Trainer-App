import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthService {
  User? _currentUser;
  
  User? get currentUser => _currentUser;

  Future<void> init() async {
    final box = await Hive.openBox('auth');
    final userData = box.get('user');
    if (userData != null) {
      _currentUser = User.fromJson(Map<String, dynamic>.from(userData));
    }
  }

  Future<void> loginAs(User user) async {
    _currentUser = user;
    final box = await Hive.openBox('auth');
    await box.put('user', user.toJson());
  }

  Future<void> logout() async {
    _currentUser = null;
    final box = await Hive.openBox('auth');
    await box.delete('user');
  }
}
