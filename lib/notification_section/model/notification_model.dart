class NotificationModel {
  final int? id;
  final String packageName;
  final String title;
  final String text;
  final DateTime time;

  NotificationModel({
    this.id,
    required this.packageName,
    required this.title,
    required this.text,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'packageName': packageName,
      'title': title,
      'text': text,
      'time': time.millisecondsSinceEpoch,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'],
      packageName: map['packageName'],
      title: map['title'],
      text: map['text'],
      time: DateTime.fromMillisecondsSinceEpoch(map['time']),
    );
  }
}