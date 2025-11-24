import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized storage service for managing local data
/// Provides type-safe access to SharedPreferences
class StorageService {
  static StorageService? _instance;
  SharedPreferences? _prefs;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  static const String _passwordKeyPrefix = 'password_';

  StorageService._();

  /// Get singleton instance
  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }

  /// Initialize storage service
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Check if storage is initialized
  bool get isInitialized => _prefs != null;

  String _passwordKey(String email) =>
      '$_passwordKeyPrefix${email.toLowerCase()}';

  // ==================== String Operations ====================
  Future<bool> setString(String key, String value) async {
    if (!isInitialized) await init();
    return await _prefs!.setString(key, value);
  }

  String? getString(String key) {
    if (!isInitialized) return null;
    return _prefs!.getString(key);
  }

  // ==================== Int Operations ====================
  Future<bool> setInt(String key, int value) async {
    if (!isInitialized) await init();
    return await _prefs!.setInt(key, value);
  }

  int? getInt(String key) {
    if (!isInitialized) return null;
    return _prefs!.getInt(key);
  }

  // ==================== Bool Operations ====================
  Future<bool> setBool(String key, bool value) async {
    if (!isInitialized) await init();
    return await _prefs!.setBool(key, value);
  }

  bool? getBool(String key) {
    if (!isInitialized) return null;
    return _prefs!.getBool(key);
  }

  // ==================== Double Operations ====================
  Future<bool> setDouble(String key, double value) async {
    if (!isInitialized) await init();
    return await _prefs!.setDouble(key, value);
  }

  double? getDouble(String key) {
    if (!isInitialized) return null;
    return _prefs!.getDouble(key);
  }

  // ==================== List Operations ====================
  Future<bool> setStringList(String key, List<String> value) async {
    if (!isInitialized) await init();
    return await _prefs!.setStringList(key, value);
  }

  List<String>? getStringList(String key) {
    if (!isInitialized) return null;
    return _prefs!.getStringList(key);
  }

  // ==================== Remove Operations ====================
  Future<bool> remove(String key) async {
    if (!isInitialized) await init();
    return await _prefs!.remove(key);
  }

  Future<bool> clear() async {
    if (!isInitialized) await init();
    return await _prefs!.clear();
  }

  // ==================== Check Operations ====================
  bool containsKey(String key) {
    if (!isInitialized) return false;
    return _prefs!.containsKey(key);
  }

  Set<String> getKeys() {
    if (!isInitialized) return {};
    return _prefs!.getKeys();
  }

  // ==================== Convenience Methods ====================
  
  /// Get authentication token
  String? getToken() => getString('token');
  
  /// Set authentication token
  Future<bool> setToken(String token) => setString('token', token);
  
  /// Remove authentication token
  Future<bool> removeToken() => remove('token');
  
  /// Check if user is logged in
  bool get isLoggedIn => getToken() != null && getToken()!.isNotEmpty;
  
  /// Get user email
  String? getUserEmail() => getString('userEmail');
  
  /// Set user email
  Future<bool> setUserEmail(String email) => setString('userEmail', email);
  
  /// Get registration stage
  int? getRegistrationStage() => getInt('registrationStage');
  
  /// Set registration stage
  Future<bool> setRegistrationStage(int stage) => setInt('registrationStage', stage);

  /// Securely store the password for biometric login
  Future<void> savePasswordForEmail(String email, String password) async {
    await _secureStorage.write(
      key: _passwordKey(email),
      value: password,
    );
  }

  /// Retrieve the stored password for the provided email (if any)
  Future<String?> getPasswordForEmail(String email) async {
    return _secureStorage.read(
      key: _passwordKey(email),
    );
  }

  /// Remove the stored password for a specific email
  Future<void> deletePasswordForEmail(String email) async {
    await _secureStorage.delete(key: _passwordKey(email));
  }
}

