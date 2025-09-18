//
////package com.example.get_notification
////
////import android.service.notification.NotificationListenerService
////import android.service.notification.StatusBarNotification
////import android.util.Log
////
////class NotificationListener : NotificationListenerService() {
////
////    override fun onNotificationPosted(sbn: StatusBarNotification?) {
////        super.onNotificationPosted(sbn)
////
////        if (sbn == null) return
////
////        try {
////            val packageName = sbn.packageName ?: "Unknown"
////            val extras = sbn.notification.extras
////            val title = extras.getString("android.title") ?: ""
////            val text = extras.getCharSequence("android.text")?.toString() ?: ""
////            val time = sbn.postTime
////
////            Log.d("NotificationListener", "Notification from: $packageName")
////            Log.d("NotificationListener", "Title: $title")
////            Log.d("NotificationListener", "Text: $text")
////
////        } catch (e: Exception) {
////            Log.e("NotificationListener", "Error processing notification: ${e.message}")
////        }
////    }
////
////    override fun onListenerConnected() {
////        super.onListenerConnected()
////        Log.d("NotificationListener", "Notification listener connected")
////    }
////}
//
//
//
//
//package com.example.get_notification
//
//import android.service.notification.NotificationListenerService
//import android.service.notification.StatusBarNotification
//import android.util.Log
//import io.flutter.plugin.common.EventChannel
//
//class NotificationListenerService : NotificationListenerService() {
//
//    companion object {
//        private var eventSink: EventChannel.EventSink? = null
//
//        fun setEventSink(sink: EventChannel.EventSink?) {
//            eventSink = sink
//        }
//    }
//
//    override fun onCreate() {
//        super.onCreate()
//        Log.d("NotificationService", "Service created")
//    }
//
//    override fun onListenerConnected() {
//        super.onListenerConnected()
//        Log.d("NotificationService", "Listener connected")
//    }
//
//    override fun onNotificationPosted(sbn: StatusBarNotification) {
//        super.onNotificationPosted(sbn)
//
//        try {
//            val packageName = sbn.packageName
//            val notification = sbn.notification
//            val title = notification.extras.getString("android.title") ?: ""
//            val text = notification.extras.getCharSequence("android.text")?.toString() ?: ""
//            val postTime = sbn.postTime
//
//            Log.d("NotificationService", "Received notification from: $packageName")
//            Log.d("NotificationService", "Title: $title")
//            Log.d("NotificationService", "Text: $text")
//
//            // Data prepare করুন Flutter এ send করার জন্য
//            val notificationData = HashMap<String, Any>()
//            notificationData["packageName"] = packageName
//            notificationData["title"] = title
//            notificationData["text"] = text
//            notificationData["time"] = postTime
//
//            // Flutter এ data send করুন
//            eventSink?.success(notificationData)
//
//        } catch (e: Exception) {
//            Log.e("NotificationService", "Error processing notification: ${e.message}")
//        }
//    }
//
//    override fun onNotificationRemoved(sbn: StatusBarNotification) {
//        super.onNotificationRemoved(sbn)
//        Log.d("NotificationService", "Notification removed: ${sbn.packageName}")
//    }
//}












package com.example.get_notification

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import io.flutter.plugin.common.EventChannel

class NotificationListenerService : NotificationListenerService() {

    companion object {
        private var eventSink: EventChannel.EventSink? = null

        fun setEventSink(sink: EventChannel.EventSink?) {
            eventSink = sink
        }
    }

    override fun onCreate() {
        super.onCreate()
        Log.d("NotificationService", "Service created")
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        Log.d("NotificationService", "Listener connected")
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        super.onNotificationPosted(sbn)

        try {
            val packageName = sbn.packageName
            val notification = sbn.notification
            val title = notification.extras.getString("android.title") ?: ""
            val text = notification.extras.getCharSequence("android.text")?.toString() ?: ""
            val postTime = sbn.postTime

            Log.d("NotificationService", "Received notification from: $packageName")
            Log.d("NotificationService", "Title: $title")
            Log.d("NotificationService", "Text: $text")

            // Prepare data to send to Flutter
            val notificationData = HashMap<String, Any>()
            notificationData["packageName"] = packageName
            notificationData["title"] = title
            notificationData["text"] = text
            notificationData["time"] = postTime

            // Send data to Flutter
            eventSink?.success(notificationData)

        } catch (e: Exception) {
            Log.e("NotificationService", "Error processing notification: ${e.message}")
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification) {
        super.onNotificationRemoved(sbn)
        Log.d("NotificationService", "Notification removed: ${sbn.packageName}")
    }
}