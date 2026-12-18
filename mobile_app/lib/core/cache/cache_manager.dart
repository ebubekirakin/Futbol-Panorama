import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheManager {
  static const String _feedCacheKey = 'cached_feed_items';
  static const String _feedCacheTimeKey = 'cached_feed_time';
  static const Duration _cacheValidDuration = Duration(minutes: 15);

  /// Feed verilerini cache'e kaydet
  static Future<void> cacheFeedData(List<Map<String, dynamic>> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(data);
      await prefs.setString(_feedCacheKey, jsonString);
      await prefs.setInt(_feedCacheTimeKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Cache hatası sessizce yutulur - production'da logging servisi kullanılabilir
    }
  }

  /// Cache'den feed verilerini oku
  static Future<List<Map<String, dynamic>>?> getCachedFeedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_feedCacheKey);
      final cacheTime = prefs.getInt(_feedCacheTimeKey);

      if (jsonString == null || cacheTime == null) {
        return null;
      }

      // Cache süresi kontrolü
      final cacheDate = DateTime.fromMillisecondsSinceEpoch(cacheTime);
      final now = DateTime.now();
      if (now.difference(cacheDate) > _cacheValidDuration) {
        // Cache süresi dolmuş
        return null;
      }

      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      // Cache okuma hatası - production'da logging servisi kullanılabilir
      return null;
    }
  }

  /// Cache'i temizle
  static Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_feedCacheKey);
      await prefs.remove(_feedCacheTimeKey);
    } catch (e) {
      // Cache temizleme hatası - production'da logging servisi kullanılabilir
    }
  }

  /// Cache'in geçerli olup olmadığını kontrol et
  static Future<bool> isCacheValid() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheTime = prefs.getInt(_feedCacheTimeKey);
      
      if (cacheTime == null) return false;

      final cacheDate = DateTime.fromMillisecondsSinceEpoch(cacheTime);
      final now = DateTime.now();
      return now.difference(cacheDate) <= _cacheValidDuration;
    } catch (e) {
      return false;
    }
  }
}
