import 'package:equatable/equatable.dart';

class NotificationItem extends Equatable {
  final int id;
  final String title;
  final String message;
  final String type; // general | exam | class | payment | result ...
  final String createdAt;
  final bool isRead;
  final String link; // optional deep/web link

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.isRead,
    required this.link,
  });

  @override
  List<Object?> get props => [id, title, message, type, createdAt, isRead, link];
}
