import 'date_parser.dart';

class AppNotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final String? referenceId;
  final bool isRead;
  final String targetRole;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type = 'general',
    this.referenceId,
    this.isRead = false,
    this.targetRole = 'all',
    required this.createdAt,
  });

  factory AppNotificationModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return AppNotificationModel(
      id: id ?? (map['id'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      type: (map['type'] ?? 'general').toString(),
      referenceId: map['referenceId']?.toString(),
      isRead: map['isRead'] == true,
      targetRole: (map['targetRole'] ?? 'all').toString(),
      createdAt: parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'body': body,
        'type': type,
        'referenceId': referenceId,
        'isRead': isRead,
        'targetRole': targetRole,
        'createdAt': createdAt.toIso8601String(),
      };
}

