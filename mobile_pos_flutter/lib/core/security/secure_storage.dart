import 'dart:convert';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:crypto/crypto.dart';

/// Secure storage service for sensitive data
/// Mock implementation for development (flutter_secure_storage temporarily disabled)
class SecureStorage {
  static SecureStorage? _instance;
  static SecureStorage get instance {
    _instance ??= SecureStorage._();
    return _instance!;
  }

  SecureStorage._();

  final Map<String, String> _storage = {}; // Mock storage for development

  /// Store encrypted data
  Future<void> storeEncrypted(String key, String value, String encryptionKey) async {
    try {
      final encrypted = _encryptData(value, encryptionKey);
      _storage[key] = encrypted;
      print('Stored encrypted data for key: $key');
    } catch (e) {
      throw Exception('Failed to store encrypted data: $e');
    }
  }

  /// Retrieve and decrypt data
  Future<String?> retrieveDecrypted(String key, String encryptionKey) async {
    try {
      final encrypted = _storage[key];
      if (encrypted == null) return null;

      final decrypted = _decryptData(encrypted, encryptionKey);
      return decrypted;
    } catch (e) {
      print('Failed to retrieve decrypted data: $e');
      return null;
    }
  }

  /// Store plain data (for non-sensitive values)
  Future<void> store(String key, String value) async {
    _storage[key] = value;
  }

  /// Retrieve plain data
  Future<String?> retrieve(String key) async {
    return _storage[key];
  }

  /// Delete data
  Future<void> delete(String key) async {
    _storage.remove(key);
  }

  /// Clear all data
  Future<void> clear() async {
    _storage.clear();
  }

  /// Check if key exists
  Future<bool> contains(String key) async {
    return _storage.containsKey(key);
  }

  /// Get all keys
  Future<List<String>> getAllKeys() async {
    return _storage.keys.toList();
  }

  // Simple XOR encryption (use proper encryption in production)
  String _encryptData(String data, String key) {
    final keyBytes = utf8.encode(key);
    final dataBytes = utf8.encode(data);

    final encrypted = <int>[];
    for (int i = 0; i < dataBytes.length; i++) {
      encrypted.add(dataBytes[i] ^ keyBytes[i % keyBytes.length]);
    }

    return base64.encode(encrypted);
  }

  String _decryptData(String encryptedData, String key) {
    final keyBytes = utf8.encode(key);
    final encrypted = base64.decode(encryptedData);

    final decrypted = <int>[];
    for (int i = 0; i < encrypted.length; i++) {
      decrypted.add(encrypted[i] ^ keyBytes[i % keyBytes.length]);
    }

    return utf8.decode(decrypted);
  }
}