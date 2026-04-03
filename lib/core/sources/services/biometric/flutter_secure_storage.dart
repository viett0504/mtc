import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static SecureStorageService? _instance;
  static SecureStorageService get instance {
    _instance ??= SecureStorageService._();
    return _instance!;
  }

  SecureStorageService._();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  // Keys
  static const String _keyUsername = 'secure_username';
  static const String _keyPassword = 'secure_password';

  // ==================== SAVE CREDENTIALS ====================
  Future<void> saveCredentials({
    required String username,
    required String password,
  }) async {
    try {
      await Future.wait([
        _storage.write(key: _keyUsername, value: username),
        _storage.write(key: _keyPassword, value: password),
      ]);
    } catch (e) {
      rethrow;
    }
  }

  // ==================== GET CREDENTIALS ====================
  Future<Map<String, String>?> getCredentials() async {
    try {
      final results = await Future.wait([
        _storage.read(key: _keyUsername),
        _storage.read(key: _keyPassword),
      ]);

      final username = results[0];
      final password = results[1];

      if (username == null || password == null) {
        return null;
      }

      return {
        'username': username,
        'password': password,
      };
    } catch (e) {
      return null;
    }
  }

  // ==================== DELETE CREDENTIALS ====================
  Future<void> deleteCredentials() async {
    try {
      await Future.wait([
        _storage.delete(key: _keyUsername),
        _storage.delete(key: _keyPassword),
      ]);
    } catch (e) {}
  }

  /// Xóa toàn bộ Secure Storage
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {}
  }

  // ==================== GET USERNAME ONLY ====================
  Future<String?> getSavedUsername() async {
    try {
      return await _storage.read(key: _keyUsername);
    } catch (e) {
      return null;
    }
  }

  Future<String?> getSavedUserPass() async {
    try {
      return await _storage.read(key: _keyPassword);
    } catch (e) {
      return null;
    }
  }
}
