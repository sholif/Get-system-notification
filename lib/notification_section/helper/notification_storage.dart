import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Local Storage Service
class NotificationStorage {
  static const String _storageKey = 'saved_notifications';

  static Future<void> saveNotification(Map<dynamic, dynamic> notification) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedNotifications = prefs.getStringList(_storageKey) ?? [];

      // Convert notification to string and add timestamp if not present
      final notificationCopy = Map<String, dynamic>.from(notification);
      if (!notificationCopy.containsKey('saveTime')) {
        notificationCopy['saveTime'] = DateTime.now().millisecondsSinceEpoch.toString();
      }

      final notificationJson = jsonEncode(notificationCopy);

      // Avoid duplicates by checking if similar notification already exists
      bool isDuplicate = savedNotifications.any((item) {
        try {
          final existing = jsonDecode(item);
          return existing['time'] == notification['time'] &&
              existing['packageName'] == notification['packageName'] &&
              existing['title'] == notification['title'];
        } catch (e) {
          return false;
        }
      });

      if (!isDuplicate) {
        savedNotifications.add(notificationJson);
        // Keep only the latest 1000 notifications to avoid storage issues
        if (savedNotifications.length > 1000) {
          savedNotifications.removeAt(0);
        }
        await prefs.setStringList(_storageKey, savedNotifications);
      }
    } catch (e) {
      print("Error saving notification: $e");
    }
  }

  static Future<List<Map<dynamic, dynamic>>> getSavedNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedNotifications = prefs.getStringList(_storageKey) ?? [];

      return savedNotifications
          .map((item) {
        try {
          return jsonDecode(item) as Map<dynamic, dynamic>;
        } catch (e) {
          return <dynamic, dynamic>{};
        }
      })
          .where((item) => item.isNotEmpty)
          .toList()
          .reversed
          .toList();
    } catch (e) {
      print("Error loading notifications: $e");
      return [];
    }
  }

  static Future<void> clearAllNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (e) {
      print("Error clearing notifications: $e");
    }
  }
}