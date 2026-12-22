import '../../domain/entities/notification_item.dart';

class NotificationModel extends NotificationItem {
  const NotificationModel({
    required super.id,
    required super.title,
    required super.message,
    required super.type,
    required super.createdAt,
    required super.isRead,
    required super.link,
  });

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  static String _str(dynamic v) => v == null ? '' : v.toString();

  static bool _toBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    final s = v.toString().toLowerCase();
    return s == '1' || s == 'true' || s == 'yes';
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: _toInt(json['id']),
      title: _str(json['title']).isNotEmpty
          ? _str(json['title'])
          : (_str(json['subject']).isNotEmpty ? _str(json['subject']) : 'Notification'),
      message: _str(json['message']).isNotEmpty
          ? _str(json['message'])
          : (_str(json['body']).isNotEmpty ? _str(json['body']) : _str(json['description'])),
      type: _str(json['type']).isNotEmpty ? _str(json['type']) : 'general',
      createdAt: _str(json['created_at']).isNotEmpty
          ? _str(json['created_at'])
          : _str(json['date']),
      isRead: _toBool(json['is_read'] ?? json['read_at'] ?? json['seen']),
      link: _str(json['link']).isNotEmpty ? _str(json['link']) : _str(json['url']),
    );
  }
}
