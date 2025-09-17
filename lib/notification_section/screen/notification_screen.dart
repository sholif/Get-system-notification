// import 'package:flutter/material.dart';
// import 'notification_service.dart';
//
// class HomePage extends StatefulWidget {
//   const HomePage({Key? key}) : super(key: key);
//
//   @override
//   _HomePageState createState() => _HomePageState();
// }
//
// class _HomePageState extends State<HomePage> {
//   bool _hasPermission = false;
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _checkPermissions();
//   }
//
//   void _checkPermissions() async {
//     try {
//       bool hasPermission = await NotificationService.checkPermission();
//       setState(() {
//         _hasPermission = hasPermission;
//         _isLoading = false;
//       });
//     } catch (e) {
//       print("Error checking permissions: $e");
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Notification History'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.settings),
//             onPressed: () {
//               _showSettingsDialog();
//             },
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : _buildBody(),
//     );
//   }
//
//   Widget _buildBody() {
//     if (!_hasPermission) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.notifications_off, size: 64, color: Colors.orange),
//             SizedBox(height: 20),
//             Text(
//               'Notification Access Required',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 10),
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 40),
//               child: Text(
//                 'This app needs notification access to show your notification history',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.grey),
//               ),
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 _grantPermission();
//               },
//               child: Text('Grant Permission'),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.notifications_active, size: 64, color: Colors.green),
//           SizedBox(height: 20),
//           Text(
//             'Notification Access Granted',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           SizedBox(height: 10),
//           Text(
//             'Your notifications will appear here',
//             style: TextStyle(color: Colors.grey),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _grantPermission() async {
//     try {
//       await NotificationService.openNotificationSettings();
//     } catch (e) {
//       print("Error opening settings: $e");
//       // Show error message to user
//       ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Could not open settings. Please enable notification access manually.'))
//       );
//     }
//   }
//
//   void _showSettingsDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Settings'),
//           content: Text('Choose an option:'),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _grantPermission();
//               },
//               child: Text('Notification Settings'),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 NotificationService.openAppSettings();
//               },
//               child: Text('App Settings'),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: Text('Cancel'),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }









import 'dart:async';

import 'package:flutter/material.dart';
import 'notification_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _hasPermission = false;
  bool _isLoading = true;
  List<Map<dynamic, dynamic>> _notifications = [];
  StreamSubscription? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _startListening();
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }

  void _checkPermissions() async {
    try {
      bool hasPermission = await NotificationService.checkPermission();
      setState(() {
        _hasPermission = hasPermission;
        _isLoading = false;
      });
    } catch (e) {
      print("Error checking permissions: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _startListening() {
    _notificationSubscription = NotificationService.notificationStream.listen(
          (notification) {
        print("Received notification: $notification");
        setState(() {
          _notifications.insert(0, notification); // নতুন notification list এর শুরুতে add করুন
        });
      },
      onError: (error) {
        print("Error in notification stream: $error");
      },
      onDone: () {
        print("Notification stream closed");
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _checkPermissions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (!_hasPermission) {
      return _buildPermissionRequest();
    }

    return _buildNotificationList();
  }

  Widget _buildPermissionRequest() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.notifications_off, size: 64, color: Colors.orange),
          const SizedBox(height: 20),
          const Text(
            'Notification Access Required',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Please enable notification access to see your notification history',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              NotificationService.openNotificationSettings();
            },
            child: const Text('Enable Notification Access'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationList() {
    if (_notifications.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No notifications yet'),
            SizedBox(height: 8),
            Text('New notifications will appear here'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final notification = _notifications[index];
        return _buildNotificationItem(notification);
      },
    );
  }

  Widget _buildNotificationItem(Map<dynamic, dynamic> notification) {
    return ListTile(
      leading: const Icon(Icons.notifications, color: Colors.blue),
      title: Text(
        notification['title']?.toString() ?? 'No Title',
        style: const TextStyle(fontWeight: FontWeight.bold),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        notification['text']?.toString() ?? 'No Text',
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        _formatTime(notification['time']),
        style: const TextStyle(color: Colors.grey, fontSize: 12),
      ),
      onLongPress: () {
        _showNotificationDetails(notification);
      },
    );
  }

  String _formatTime(dynamic time) {
    if (time == null) return '';

    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(time.toString()));
      return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  void _showNotificationDetails(Map<dynamic, dynamic> notification) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Notification Details'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('App: ${notification['packageName'] ?? 'Unknown'}'),
                const SizedBox(height: 10),
                Text('Title: ${notification['title'] ?? 'No Title'}'),
                const SizedBox(height: 10),
                Text('Message: ${notification['text'] ?? 'No Text'}'),
                const SizedBox(height: 10),
                Text('Time: ${_formatTime(notification['time'])}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Settings'),
          content: const Text('What would you like to do?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                NotificationService.openNotificationSettings();
              },
              child: const Text('Notification Settings'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}