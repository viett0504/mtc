// ============= controller.dart =============
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

class NewsController extends GetxController {
  static NewsController get call => Get.find();

  // Trạng thái loading của WebView
  var isLoadingWeb = true.obs;

  // ========== WebViewController Cache (Lưu trong RAM) ==========

  // Giới hạn số lượng WebView được cache (tránh tốn RAM)
  static const int _maxWebViewCacheSize = 5;

  // Map lưu trữ WebView đã tạo (key: blogId, value: WebView + thời gian truy cập)
  static final Map<int, _CachedWebView> _webViewCache = {};

  // List theo dõi thứ tự truy cập (LRU - Least Recently Used)
  static final List<int> _accessOrder = [];

  // ========== URL Cache (Lưu trong Storage) ==========

  // Prefix cho SharedPreferences keys
  static const String _urlCachePrefix = 'blog_url_';
  static const String _cacheTimePrefix = 'cache_time_';

  // Thời gian cache URL (24 giờ)
  static const Duration _cacheDuration = Duration(hours: 24);

  // ========== Quản lý WebViewController Cache ==========

  /// Kiểm tra WebView đã được cache chưa
  bool hasWebViewInCache(int blogId) => _webViewCache.containsKey(blogId);

  /// Lấy WebView đã cache (nếu có)
  WebViewController? getCachedWebView(int blogId) {
    if (!_webViewCache.containsKey(blogId)) return null;

    // Cập nhật thứ tự truy cập (đưa lên cuối list - mới nhất)
    _accessOrder.remove(blogId);
    _accessOrder.add(blogId);

    // Cập nhật thời gian truy cập
    _webViewCache[blogId]?.lastAccessed = DateTime.now();

    return _webViewCache[blogId]?.controller;
  }

  /// Lưu WebView vào cache
  void cacheWebView(int blogId, WebViewController controller) {
    // Nếu đã đạt giới hạn, xóa WebView cũ nhất
    if (_webViewCache.length >= _maxWebViewCacheSize) {
      _evictOldestWebView();
    }

    // Lưu WebView mới vào cache
    _webViewCache[blogId] = _CachedWebView(
      controller: controller,
      lastAccessed: DateTime.now(),
    );

    // Cập nhật thứ tự truy cập
    _accessOrder.remove(blogId);
    _accessOrder.add(blogId);
  }

  /// Xóa WebView cũ nhất (LRU eviction)
  void _evictOldestWebView() {
    if (_accessOrder.isEmpty) return;

    // Lấy blogId cũ nhất (đầu list)
    final oldestId = _accessOrder.first;

    // Xóa khỏi cache
    _webViewCache.remove(oldestId);
    _accessOrder.removeAt(0);
  }

  // ========== Quản lý URL Cache (Storage) ==========

  /// Lưu URL vào storage để sử dụng offline
  Future<void> saveUrlToCache(int blogId, String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Lưu URL
      await prefs.setString('$_urlCachePrefix$blogId', url);

      // Lưu thời gian cache
      await prefs.setString(
        '$_cacheTimePrefix$blogId',
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      debugPrint('[Storage] Lỗi khi lưu URL: $e');
    }
  }

  /// Lấy URL từ storage
  Future<String?> getUrlFromCache(int blogId) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Kiểm tra cache còn hợp lệ không (chưa quá 24 giờ)
      final cacheTimeStr = prefs.getString('$_cacheTimePrefix$blogId');
      if (cacheTimeStr != null) {
        final cacheTime = DateTime.parse(cacheTimeStr);

        // Nếu đã quá hạn, xóa cache
        if (DateTime.now().difference(cacheTime) >= _cacheDuration) {
          await _clearUrlCache(blogId);
          return null;
        }
      }

      // Lấy URL từ storage
      final url = prefs.getString('$_urlCachePrefix$blogId');
      return url;
    } catch (e) {
      return null;
    }
  }

  /// Xóa URL cache của một blog cụ thể
  Future<void> _clearUrlCache(int blogId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_urlCachePrefix$blogId');
    await prefs.remove('$_cacheTimePrefix$blogId');
  }

  // ========== Các phương thức Clear Cache ==========

  /// Xóa toàn bộ cache (RAM + Storage)
  static Future<void> clearAllCache() async {
    // Xóa WebView cache trong RAM
    _webViewCache.clear();
    _accessOrder.clear();

    // Xóa URL cache trong Storage
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    for (final key in keys) {
      if (key.startsWith(_urlCachePrefix) || key.startsWith(_cacheTimePrefix)) {
        await prefs.remove(key);
      }
    }
  }

  /// Xóa cache của một blog cụ thể
  static Future<void> clearBlogCache(int blogId) async {
    // Xóa WebView cache
    _webViewCache.remove(blogId);
    _accessOrder.remove(blogId);

    // Xóa URL cache
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_urlCachePrefix$blogId');
    await prefs.remove('$_cacheTimePrefix$blogId');
  }

  /// Xóa các WebView không được sử dụng trong thời gian dài
  static Future<void> clearInactiveWebViews({
    Duration inactiveFor = const Duration(minutes: 10),
  }) async {
    final now = DateTime.now();
    final toRemove = <int>[];

    // Tìm các WebView không hoạt động
    _webViewCache.forEach((id, cached) {
      if (now.difference(cached.lastAccessed) > inactiveFor) {
        toRemove.add(id);
      }
    });

    // Xóa các WebView không hoạt động
    for (final id in toRemove) {
      _webViewCache.remove(id);
      _accessOrder.remove(id);
    }
  }

  /// Xóa cache đã hết hạn (> 24 giờ)
  static Future<void> clearExpiredCache() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    for (final key in keys) {
      if (key.startsWith(_cacheTimePrefix)) {
        // Lấy blogId từ key
        final blogIdStr = key.replaceFirst(_cacheTimePrefix, '');
        final blogId = int.tryParse(blogIdStr);

        if (blogId != null) {
          final cacheTimeStr = prefs.getString(key);
          if (cacheTimeStr != null) {
            final cacheTime = DateTime.parse(cacheTimeStr);

            // Kiểm tra đã hết hạn chưa
            if (DateTime.now().difference(cacheTime) >= _cacheDuration) {
              await clearBlogCache(blogId);
            }
          }
        }
      }
    }
  }

  /// Lấy thông tin về cache hiện tại
  static Future<Map<String, dynamic>> getCacheInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    int totalBytes = 0;
    int urlCount = 0;

    // Tính tổng dung lượng URL cache
    for (final key in keys) {
      if (key.startsWith(_urlCachePrefix)) {
        final value = prefs.getString(key);
        if (value != null) {
          totalBytes += value.length;
          urlCount++;
        }
      }
    }

    // Convert bytes sang MB
    final mb = totalBytes / (1024 * 1024);

    return {
      'size': '${mb.toStringAsFixed(2)} MB',
      'urlCount': urlCount,
      'webViewCount': _webViewCache.length,
    };
  }

  @override
  void onClose() {
    // Dọn dẹp các WebView không hoạt động khi controller bị dispose
    clearInactiveWebViews();
    super.onClose();
  }
}

/// Class helper để lưu trữ WebView và thời gian truy cập
class _CachedWebView {
  final WebViewController controller;
  DateTime lastAccessed;

  _CachedWebView({
    required this.controller,
    required this.lastAccessed,
  });
}
