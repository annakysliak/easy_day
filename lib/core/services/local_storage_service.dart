import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_item.dart';

class LocalStorageService {
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserPhotoUrl = 'user_photo_url';
  static const String _keyNotificationsEnabled = 'notifications_enabled';
  static const String _keyDefaultPriority = 'default_priority';
  static const String _keyCachedTasks = 'cached_tasks';

  // Збереження даних профілю користувача
  Future<void> saveUserProfile({
    required String name,
    required String email,
    String? photoUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUserEmail, email);
    if (photoUrl != null) {
      await prefs.setString(_keyUserPhotoUrl, photoUrl);
    } else {
      await prefs.remove(_keyUserPhotoUrl);
    }
  }

  Future<Map<String, String?>> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyUserName),
      'email': prefs.getString(_keyUserEmail),
      'photoUrl': prefs.getString(_keyUserPhotoUrl),
    };
  }

  // Налаштування застосунку в профілі користувача
  Future<void> saveAppSettings({
    required bool notificationsEnabled,
    required String defaultPriority,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotificationsEnabled, notificationsEnabled);
    await prefs.setString(_keyDefaultPriority, defaultPriority);
  }

  Future<Map<String, Object>> getAppSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'notificationsEnabled': prefs.getBool(_keyNotificationsEnabled) ?? true,
      'defaultPriority': prefs.getString(_keyDefaultPriority) ?? 'Високий',
    };
  }

  // Локальне кешування списку справ на пристрої
  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_keyCachedTasks, encoded);
  }

  Future<List<TaskItem>?> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCachedTasks);
    if (raw == null || raw.isEmpty) return null;

    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => TaskItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // Очищення персональних даних при виході з акаунту
  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserPhotoUrl);
  }
}