import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing cached data with timestamps
/// Ensures data is only fetched when cache is outdated or empty
class CacheService {
  static const String _cachePrefix = 'cache_';
  static const String _timestampPrefix = 'timestamp_';
  static const Duration _defaultCacheDuration = Duration(minutes: 5);

  /// Save data to cache with timestamp
  Future<void> saveCache(String key, dynamic data, {Duration? cacheDuration}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cachePrefix$key';
      final timestampKey = '$_timestampPrefix$key';
      
      final jsonString = jsonEncode(data);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      await prefs.setString(cacheKey, jsonString);
      await prefs.setInt(timestampKey, timestamp);
    } catch (e) {
      print('Error saving cache: $e');
    }
  }

  /// Get cached data if it exists and is not expired
  Future<Map<String, dynamic>?> getCache(String key, {Duration? cacheDuration}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cachePrefix$key';
      final timestampKey = '$_timestampPrefix$key';
      
      final cachedData = prefs.getString(cacheKey);
      final timestamp = prefs.getInt(timestampKey);
      
      if (cachedData == null || timestamp == null) {
        return null;
      }
      
      final duration = cacheDuration ?? _defaultCacheDuration;
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      
      if (now.difference(cacheTime) > duration) {
        // Cache expired
        await clearCache(key);
        return null;
      }
      
      return jsonDecode(cachedData) as Map<String, dynamic>;
    } catch (e) {
      print('Error getting cache: $e');
      return null;
    }
  }

  /// Check if cache exists and is valid
  Future<bool> isCacheValid(String key, {Duration? cacheDuration}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestampKey = '$_timestampPrefix$key';
      final timestamp = prefs.getInt(timestampKey);
      
      if (timestamp == null) return false;
      
      final duration = cacheDuration ?? _defaultCacheDuration;
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      
      return now.difference(cacheTime) <= duration;
    } catch (e) {
      return false;
    }
  }

  /// Clear specific cache
  Future<void> clearCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cachePrefix$key';
      final timestampKey = '$_timestampPrefix$key';
      
      await prefs.remove(cacheKey);
      await prefs.remove(timestampKey);
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  /// Clear all caches
  Future<void> clearAllCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      for (final key in keys) {
        if (key.startsWith(_cachePrefix) || key.startsWith(_timestampPrefix)) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      print('Error clearing all cache: $e');
    }
  }

  /// Force refresh by clearing cache
  Future<void> forceRefresh(String key) async {
    await clearCache(key);
  }
}

