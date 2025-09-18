// // import 'package:flutter/services.dart';
// //
// // class NotificationService {
// //   static const MethodChannel _channel =
// //   MethodChannel('com.example.get_notification/notifications');
// //
// //   // পারমিশন চেক করার মেথড
// //   static Future<bool> checkPermission() async {
// //     try {
// //       final bool result = await _channel.invokeMethod('checkPermission');
// //       return result;
// //     } on PlatformException catch (e) {
// //       print("Failed to check permission: '${e.message}'.");
// //       return false;
// //     }
// //   }
// //
// //   // নোটিফিকেশন সেটিংস খোলার মেথড
// //   static Future<void> openNotificationSettings() async {
// //     try {
// //       await _channel.invokeMethod('openNotificationSettings');
// //     } on PlatformException catch (e) {
// //       print("Failed to open notification settings: '${e.message}'.");
// //       // Fallback: সরাসরি app settings open করার try করুন
// //       await openAppSettings();
// //     }
// //   }
// //
// //   // অ্যাপ সেটিংস খোলার মেথড
// //   static Future<void> openAppSettings() async {
// //     try {
// //       await _channel.invokeMethod('openAppSettings');
// //     } on PlatformException catch (e) {
// //       print("Failed to open app settings: '${e.message}'.");
// //     }
// //   }
// // }
//
//
// import 'package:flutter/services.dart';
//
// class NotificationService {
//   static const MethodChannel _methodChannel =
//   MethodChannel('com.example.get_notification/notifications');
//
//   static const EventChannel _eventChannel =
//   EventChannel('com.example.get_notification/notification_events');
//
//   // Permission check method
//   static Future<bool> checkPermission() async {
//     try {
//       final bool result = await _methodChannel.invokeMethod('checkPermission');
//       return result;
//     } on PlatformException catch (e) {
//       print("Failed to check permission: '${e.message}'.");
//       return false;
//     }
//   }
//
//   // Notification settings open method
//   static Future<void> openNotificationSettings() async {
//     try {
//       await _methodChannel.invokeMethod('openNotificationSettings');
//     } on PlatformException catch (e) {
//       print("Failed to open notification settings: '${e.message}'.");
//     }
//   }
//
//   // Notification stream - EventChannel থেকে data receive করতে
//   static Stream<Map<dynamic, dynamic>> get notificationStream {
//     return _eventChannel.receiveBroadcastStream().map((dynamic event) {
//       return Map<dynamic, dynamic>.from(event);
//     });
//   }
// }

import 'package:flutter/services.dart';

class NotificationService {
  static const MethodChannel _methodChannel =
  MethodChannel('com.example.get_notification/notifications');

  static const EventChannel _eventChannel =
  EventChannel('com.example.get_notification/notification_events');

  // Permission check method
  static Future<bool> checkPermission() async {
    try {
      final bool result = await _methodChannel.invokeMethod('checkPermission');
      return result;
    } on PlatformException catch (e) {
      print("Failed to check permission: '${e.message}'.");
      return false;
    }
  }

  // Notification settings open method
  static Future<void> openNotificationSettings() async {
    try {
      await _methodChannel.invokeMethod('openNotificationSettings');
    } on PlatformException catch (e) {
      print("Failed to open notification settings: '${e.message}'.");
    }
  }

  // App settings open method
  static Future<void> openAppSettings() async {
    try {
      await _methodChannel.invokeMethod('openAppSettings');
    } on PlatformException catch (e) {
      print("Failed to open app settings: '${e.message}'.");
    }
  }

  // Notification stream - Receive data from EventChannel
  static Stream<Map<dynamic, dynamic>> get notificationStream {
    return _eventChannel.receiveBroadcastStream().map((dynamic event) {
      return Map<dynamic, dynamic>.from(event);
    });
  }
}