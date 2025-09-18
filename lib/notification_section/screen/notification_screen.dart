// import 'package:flutter/material.dart';
// import 'package:get_notification/notification_section/screen/details_screen.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_feather_icons/flutter_feather_icons.dart';
// import 'package:animate_do/animate_do.dart';
// import 'dart:async';
// import 'package:get_notification/notification_section/screen/notification_service.dart';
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
//   List<Map<dynamic, dynamic>> _notifications = [];
//   StreamSubscription? _notificationSubscription;
//
//   @override
//   void initState() {
//     super.initState();
//     _checkPermissions();
//     _startListening();
//   }
//
//   @override
//   void dispose() {
//     _notificationSubscription?.cancel();
//     super.dispose();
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
//   void _startListening() {
//     _notificationSubscription = NotificationService.notificationStream.listen(
//           (notification) {
//         print("Received notification: $notification");
//         setState(() {
//           _notifications.insert(0, notification);
//         });
//       },
//       onError: (error) {
//         print("Error in notification stream: $error");
//       },
//       onDone: () {
//         print("Notification stream closed");
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Notification History',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: 20,
//             color: Colors.white,
//           ),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF6B48FF), Color(0xFF00C4B4)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(FeatherIcons.settings, color: Colors.white),
//             onPressed: _showSettingsDialog,
//           ),
//           IconButton(
//             icon: const Icon(FeatherIcons.refreshCw, color: Colors.white),
//             onPressed: _checkPermissions,
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _buildBody(),
//     );
//   }
//
//   Widget _buildBody() {
//     if (!_hasPermission) {
//       return _buildPermissionRequest();
//     }
//     return _buildNotificationList();
//   }
//
//   Widget _buildPermissionRequest() {
//     return Center(
//       child: FadeInUp(
//         duration: const Duration(milliseconds: 800),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(FeatherIcons.bellOff, size: 80, color: Colors.orangeAccent),
//             const SizedBox(height: 20),
//             Text(
//               'Notification Access Required',
//               style: GoogleFonts.poppins(
//                 fontSize: 22,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 40),
//               child: Text(
//                 'Please enable notification access to view your notification history.',
//                 textAlign: TextAlign.center,
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   color: Colors.grey[600],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton(
//               onPressed: () {
//                 NotificationService.openNotificationSettings();
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF6B48FF),
//                 padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 elevation: 5,
//               ),
//               child: Text(
//                 'Enable Access',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildNotificationList() {
//     if (_notifications.isEmpty) {
//       return Center(
//         child: FadeIn(
//           duration: const Duration(milliseconds: 800),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(FeatherIcons.bell, size: 80, color: Colors.grey),
//               const SizedBox(height: 16),
//               Text(
//                 'No Notifications Yet',
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey[700],
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'New notifications will appear here.',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   color: Colors.grey[500],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return ListView.builder(
//       padding: const EdgeInsets.all(12),
//       itemCount: _notifications.length,
//       itemBuilder: (context, index) {
//         return FadeInUp(
//           duration: Duration(milliseconds: 300 + (index * 100)),
//           child: _buildNotificationItem(_notifications[index]),
//         );
//       },
//     );
//   }
//
//   Widget _buildNotificationItem(Map<dynamic, dynamic> notification) {
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: ListTile(
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         leading: CircleAvatar(
//           backgroundColor: const Color(0xFF6B48FF).withOpacity(0.2),
//           child: const Icon(FeatherIcons.bell, color: Color(0xFF6B48FF)),
//         ),
//         title: Text(
//           notification['title']?.toString() ?? 'No Title',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             fontSize: 16,
//             color: Colors.black87,
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//         subtitle: Text(
//           notification['text']?.toString() ?? 'No Text',
//           style: GoogleFonts.poppins(
//             fontSize: 14,
//             color: Colors.grey[600],
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//         trailing: Text(
//           _formatTime(notification['time']),
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             color: Colors.grey[500],
//           ),
//         ),
//         onTap: () {
//           _navigateToDetailScreen(notification);
//         },
//         onLongPress: () {
//           _showNotificationDetails(notification);
//         },
//       ),
//     );
//   }
//
//   String _formatTime(dynamic time) {
//     if (time == null) return '';
//     try {
//       final date = DateTime.fromMillisecondsSinceEpoch(int.parse(time.toString()));
//       return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return '';
//     }
//   }
//
//   void _navigateToDetailScreen(Map<dynamic, dynamic> notification) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => NotificationDetailScreen(notification: notification),
//       ),
//     );
//   }
//
//   void _showNotificationDetails(Map<dynamic, dynamic> notification) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           title: Text(
//             'Quick View',
//             style: GoogleFonts.poppins(
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF6B48FF),
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'App: ${notification['packageName'] ?? 'Unknown'}',
//                   style: GoogleFonts.poppins(fontSize: 14),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Title: ${notification['title'] ?? 'No Title'}',
//                   style: GoogleFonts.poppins(fontSize: 14),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Message: ${notification['text'] ?? 'No Text'}',
//                   style: GoogleFonts.poppins(fontSize: 14),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Time: ${_formatFullTime(notification['time'])}',
//                   style: GoogleFonts.poppins(fontSize: 14),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: Text(
//                 'Close',
//                 style: GoogleFonts.poppins(
//                   color: const Color(0xFF6B48FF),
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   String _formatFullTime(dynamic time) {
//     if (time == null) return 'Unknown';
//     try {
//       final date = DateTime.fromMillisecondsSinceEpoch(int.parse(time.toString()));
//       return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return 'Unknown';
//     }
//   }
//
//   void _showSettingsDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           title: Text(
//             'Settings',
//             style: GoogleFonts.poppins(
//               fontWeight: FontWeight.w600,
//               color: const Color(0xFF6B48FF),
//             ),
//           ),
//           content: Text(
//             'What would you like to do?',
//             style: GoogleFonts.poppins(fontSize: 14),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 NotificationService.openNotificationSettings();
//               },
//               child: Text(
//                 'Notification Settings',
//                 style: GoogleFonts.poppins(
//                   color: const Color(0xFF6B48FF),
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: Text(
//                 'Cancel',
//                 style: GoogleFonts.poppins(
//                   color: Colors.grey[600],
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }



import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_notification/notification_section/helper/notification_storage.dart';

import 'details_screen.dart';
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
  List<Map<dynamic, dynamic>> _savedNotifications = [];
  StreamSubscription? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _loadSavedNotifications();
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

  void _loadSavedNotifications() async {
    final saved = await NotificationStorage.getSavedNotifications();
    setState(() {
      _savedNotifications = saved;
    });
  }

  void _startListening() {
    _notificationSubscription = NotificationService.notificationStream.listen(
          (notification) async {
        print("Received notification: $notification");

        // Save notification to local storage automatically
        await NotificationStorage.saveNotification(notification);

        // Reload saved notifications
        _loadSavedNotifications();

        setState(() {
          _notifications.insert(0, notification); // Add new notification to the beginning of the list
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

  void _clearAllNotifications() async {
    await NotificationStorage.clearAllNotifications();
    _loadSavedNotifications();
    setState(() {
      _notifications.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications cleared'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification History'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _checkPermissions();
              _loadSavedNotifications();
            },
          ),
          // if (_savedNotifications.isNotEmpty)
          //   IconButton(
          //     icon: const Icon(Icons.delete_sweep),
          //     onPressed: _clearAllNotifications,
          //     tooltip: 'Clear all notifications',
          //   ),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[700],
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Enable Notification Access'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationList() {
    final allNotifications = [..._notifications, ..._savedNotifications];

    if (allNotifications.isEmpty) {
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
      itemCount: allNotifications.length,
      itemBuilder: (context, index) {
        final notification = allNotifications[index];
        return _buildNotificationItem(notification);
      },
    );
  }

  Widget _buildNotificationItem(Map<dynamic, dynamic> notification) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.blue[100],
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.notifications, color: Colors.blue[700]),
        ),
        title: Text(
          notification['title']?.toString() ?? 'No Title',
          style: const TextStyle(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              notification['text']?.toString() ?? 'No Text',
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(notification['time']),
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
        onTap: () {
          _navigateToDetailScreen(notification);
        },
        onLongPress: () {
          _showNotificationDetails(notification);
        },
      ),
    );
  }

  String _formatTime(dynamic time) {
    if (time == null) return '';

    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(time.toString()));
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return '';
    }
  }

  void _navigateToDetailScreen(Map<dynamic, dynamic> notification) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationDetailScreen(notification: notification),
      ),
    );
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
                const SizedBox(height:10),
                Text('Message: ${notification['text'] ?? 'No Text'}'),
                const SizedBox(height:10),
                Text('Time: ${_formatFullTime(notification['time'])}'),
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

  String _formatFullTime(dynamic time) {
    if (time == null) return 'Unknown';

    try {
      final date = DateTime.fromMillisecondsSinceEpoch(int.parse(time.toString()));
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown';
    }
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

