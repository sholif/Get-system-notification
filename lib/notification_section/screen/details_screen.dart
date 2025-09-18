import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_notification/notification_section/helper/notification_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

class NotificationDetailScreen extends StatefulWidget {
  final Map<dynamic, dynamic> notification;

  const NotificationDetailScreen({Key? key, required this.notification}) : super(key: key);

  @override
  State<NotificationDetailScreen> createState() => _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  bool _isSaved = false;
  final String _storageKey = 'saved_notifications';

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
  }

  void _checkIfSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final savedNotifications = prefs.getStringList(_storageKey) ?? [];
    final currentNotificationJson = jsonEncode(widget.notification);

    setState(() {
      _isSaved = savedNotifications.any((item) => item == currentNotificationJson);
    });
  }

  void _saveNotification() async {
    await NotificationStorage.saveNotification(widget.notification);

    setState(() {
      _isSaved = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removeNotification() async {
    final prefs = await SharedPreferences.getInstance();
    final savedNotifications = prefs.getStringList(_storageKey) ?? [];
    final currentNotificationJson = jsonEncode(widget.notification);

    savedNotifications.remove(currentNotificationJson);
    await prefs.setStringList(_storageKey, savedNotifications);

    setState(() {
      _isSaved = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification removed from saved items.'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _copyToClipboard() {
    final notificationText = _formatNotificationData(widget.notification);
    Clipboard.setData(ClipboardData(text: notificationText));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard!'),
        backgroundColor: Colors.blue,
      ),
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

  String _extractAppName(String packageName) {
    List<String> parts = packageName.split('.');
    if (parts.isNotEmpty) {
      String lastPart = parts.last;
      return lastPart[0].toUpperCase() + lastPart.substring(1);
    }
    return packageName;
  }

  String _formatNotificationData(Map<dynamic, dynamic> notification) {
    String result = '';
    notification.forEach((key, value) {
      result += '$key: $value\n';
    });
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Details'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.content_copy),
            onPressed: _copyToClipboard,
            tooltip: 'Copy details',
          ),
          IconButton(
            icon: Icon(_isSaved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: _isSaved ? _removeNotification : _saveNotification,
            tooltip: _isSaved ? 'Remove from saved' : 'Save notification',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with app icon and name
            _buildAppHeader(context),

            const SizedBox(height: 24),

            // Content Section
            _buildSectionTitle('Content', Icons.text_snippet),
            _buildDetailCard(
              children: [
                _buildDetailRow('Title', widget.notification['title']?.toString() ?? 'No Title', Icons.title),
                const SizedBox(height: 12),
                _buildDetailRow('Message', widget.notification['text']?.toString() ?? 'No Text', Icons.message),
                if (widget.notification.containsKey('subText'))
                  _buildDetailRow('Subtext', widget.notification['subText']?.toString() ?? '', Icons.subtitles),
                if (widget.notification.containsKey('summaryText'))
                  _buildDetailRow('Summary', widget.notification['summaryText']?.toString() ?? '', Icons.summarize),
                if (widget.notification.containsKey('infoText'))
                  _buildDetailRow('Info Text', widget.notification['infoText']?.toString() ?? '', Icons.info),
                if (widget.notification.containsKey('bigText'))
                  _buildDetailRow('Big Text', widget.notification['bigText']?.toString() ?? '', Icons.format_size),
              ],
            ),

            const SizedBox(height: 20),

            // Time Section
            _buildSectionTitle('Timing', Icons.access_time),
            _buildDetailCard(
              children: [
                _buildDetailRow('Received', _formatFullTime(widget.notification['time']), Icons.notifications_active),
                _buildDetailRow('Timestamp', widget.notification['time']?.toString() ?? 'N/A', Icons.confirmation_number),
                if (widget.notification.containsKey('when'))
                  _buildDetailRow('When', _formatFullTime(widget.notification['when']), Icons.calendar_today),
                if (widget.notification.containsKey('creationTime'))
                  _buildDetailRow('Creation Time', _formatFullTime(widget.notification['creationTime']), Icons.create),
              ],
            ),


            //
            // const SizedBox(height: 20),
            //
            // // Raw Data Section (for debugging)
            // _buildSectionTitle('Raw Data', Icons.code),
            // _buildDetailCard(
            //   children: [
            //     Container(
            //       padding: const EdgeInsets.all(12),
            //       decoration: BoxDecoration(
            //         color: Colors.grey[100],
            //         borderRadius: BorderRadius.circular(8),
            //       ),
            //       child: Text(
            //         _formatNotificationData(widget.notification),
            //         style: const TextStyle(fontFamily: 'Monospace', fontSize: 12),
            //       ),
            //     ),
            //   ],
            // ),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to List'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _copyToClipboard,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy All'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppHeader(BuildContext context) {
    final packageName = widget.notification['packageName']?.toString() ?? 'Unknown';
    final appName = _extractAppName(packageName);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.notifications,
                color: Theme.of(context).colorScheme.primary,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    packageName,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatFullTime(widget.notification['time']),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value.isNotEmpty ? value : 'Not available',
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}