import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'database_helper.dart';

/// Authentication Service
/// Quản lý đăng ký, đăng nhập, đăng xuất với SQLite
class AuthService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Hash password với SHA256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Đăng ký tài khoản mới
  Future<User?> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String role = 'user',
  }) async {
    try {
      // Kiểm tra email đã tồn tại
      final existingUser = await _db.getUserByEmail(email);
      if (existingUser != null) {
        throw Exception('Email đã được sử dụng');
      }

      // Tạo user mới
      final userId = 'user-${DateTime.now().millisecondsSinceEpoch}';
      final passwordHash = _hashPassword(password);

      final userData = {
        'id': userId,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'password_hash': passwordHash,
        'role': role,
        'registered_at': DateTime.now().toIso8601String(),
      };

      await _db.insertUser(userData);

      // Lưu session
      await _saveSession(userId);

      return User(
        id: userId,
        email: email,
        fullName: fullName,
        phone: phone,
        role: role,
        registeredAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Đăng ký thất bại: $e');
    }
  }

  /// Đăng nhập
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      final userData = await _db.getUserByEmail(email);
      
      if (userData == null) {
        throw Exception('Email không tồn tại');
      }

      final passwordHash = _hashPassword(password);
      if (userData['password_hash'] != passwordHash) {
        throw Exception('Mật khẩu không đúng');
      }

      // Lưu session
      await _saveSession(userData['id']);

      return User(
        id: userData['id'],
        email: userData['email'],
        fullName: userData['full_name'],
        phone: userData['phone'],
        role: userData['role'],
        registeredAt: DateTime.parse(userData['registered_at']),
      );
    } catch (e) {
      throw Exception('Đăng nhập thất bại: $e');
    }
  }

  /// Đăng xuất
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
  }

  /// Lấy user hiện tại từ session
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');
      
      if (userId == null) return null;

      final userData = await _db.getUserById(userId);
      if (userData == null) return null;

      return User(
        id: userData['id'],
        email: userData['email'],
        fullName: userData['full_name'],
        phone: userData['phone'],
        role: userData['role'],
        registeredAt: DateTime.parse(userData['registered_at']),
      );
    } catch (e) {
      return null;
    }
  }

  /// Cập nhật thông tin user
  Future<void> updateProfile({
    required String userId,
    String? fullName,
    String? phone,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['full_name'] = fullName;
      if (phone != null) updates['phone'] = phone;

      if (updates.isNotEmpty) {
        await _db.updateUser(userId, updates);
      }
    } catch (e) {
      throw Exception('Cập nhật thông tin thất bại: $e');
    }
  }

  /// Đổi mật khẩu
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final userData = await _db.getUserById(userId);
      if (userData == null) {
        throw Exception('Không tìm thấy user');
      }

      final currentPasswordHash = _hashPassword(currentPassword);
      if (userData['password_hash'] != currentPasswordHash) {
        throw Exception('Mật khẩu hiện tại không đúng');
      }

      final newPasswordHash = _hashPassword(newPassword);
      await _db.updateUser(userId, {'password_hash': newPasswordHash});
    } catch (e) {
      throw Exception('Đổi mật khẩu thất bại: $e');
    }
  }

  /// Lưu session
  Future<void> _saveSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', userId);
  }
}
