import 'package:equatable/equatable.dart';

class LiveClassItem extends Equatable {
  final int id;
  final String title;
  final String className;
  final String subjectName;
  final String batchName;
  final int method; // 1 = Zoom meeting, else external link
  final String zoomMeetingId;
  final String zoomPassword;
  final String link;
  final String startTime;
  final int duration; // minutes
  final String status; // upcoming / live / ended
  final String joinUrl; // ready-to-open URL (zoom or external)

  const LiveClassItem({
    required this.id,
    required this.title,
    required this.className,
    required this.subjectName,
    required this.batchName,
    required this.method,
    required this.zoomMeetingId,
    required this.zoomPassword,
    required this.link,
    required this.startTime,
    required this.duration,
    required this.status,
    required this.joinUrl,
  });

  bool get isEnded => status.toLowerCase() == 'ended';
  bool get isLive => status.toLowerCase() == 'live';

  @override
  List<Object?> get props => [
    id,
    title,
    className,
    subjectName,
    batchName,
    method,
    zoomMeetingId,
    zoomPassword,
    link,
    startTime,
    duration,
    status,
    joinUrl,
  ];
}
