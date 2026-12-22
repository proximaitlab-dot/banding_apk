import '../../domain/entities/live_class_item.dart';

class LiveClassModel extends LiveClassItem {
  const LiveClassModel({
    required super.id,
    required super.title,
    required super.className,
    required super.subjectName,
    required super.batchName,
    required super.method,
    required super.zoomMeetingId,
    required super.zoomPassword,
    required super.link,
    required super.startTime,
    required super.duration,
    required super.status,
    required super.joinUrl,
  });

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  static String _str(dynamic v) => v == null ? '' : v.toString();

  factory LiveClassModel.fromJson(Map<String, dynamic> json) {
    final method = _toInt(json['method']);
    final meetingId = _str(json['zoom_meeting_id']);
    final password = _str(json['zoom_password']);
    final link = _str(json['link']);

    // Prefer server-computed join_url; otherwise build a sensible one.
    String join = _str(json['join_url']);
    if (join.isEmpty) {
      if (method == 1 && meetingId.isNotEmpty) {
        final digits = meetingId.replaceAll(RegExp(r'\D'), '');
        join = 'https://zoom.us/j/$digits';
        if (password.isNotEmpty) join += '?pwd=$password';
      } else if (link.isNotEmpty) {
        join = link;
      }
    }

    return LiveClassModel(
      id: _toInt(json['id']),
      title: _str(json['title']).isNotEmpty
          ? _str(json['title'])
          : (_str(json['topic']).isNotEmpty ? _str(json['topic']) : 'Live Class'),
      className: _str(json['class_name']).isNotEmpty
          ? _str(json['class_name'])
          : _str(json['cl_name']),
      subjectName: _str(json['subject_name']).isNotEmpty
          ? _str(json['subject_name'])
          : _str(json['sb_name']),
      batchName: _str(json['batch_name']),
      method: method,
      zoomMeetingId: meetingId,
      zoomPassword: password,
      link: link,
      startTime: _str(json['start_time']),
      duration: _toInt(json['duration']),
      status: _str(json['status']),
      joinUrl: join,
    );
  }
}
