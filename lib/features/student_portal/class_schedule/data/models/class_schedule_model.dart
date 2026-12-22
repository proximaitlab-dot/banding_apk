import '../../domain/entities/class_schedule.dart';

class ClassScheduleModel extends ClassSchedule {
  const ClassScheduleModel({
    required super.id,
    required super.subjectName,
    required super.teacherName,
    required super.startTime,
    required super.endTime,
    required super.room,
    required super.dayName,
  });

  factory ClassScheduleModel.fromJson(Map<String, dynamic> json) {
    // Extract subject name from nested object
    final subject = json['subject'] as Map<String, dynamic>?;
    final subjectName = subject?['subject_name'] ?? 'Unknown Subject';

    // Extract teacher name from nested object
    final teacher = json['teacher'] as Map<String, dynamic>?;
    final teacherName = teacher?['name'] ?? 'Unknown Teacher';

    return ClassScheduleModel(
      id: json['id']?.toString() ?? '',
      subjectName: subjectName.toString().trim(),
      teacherName: teacherName.toString().trim(),
      startTime: _formatTime(json['start_time'] ?? ''),
      endTime: _formatTime(json['end_time'] ?? ''),
      room: json['class_room']?.toString() ?? 'N/A',
      dayName: json['day'] ?? '',
    );
  }

  static String _formatTime(String time) {
    if (time.isEmpty) return '';
    try {
      final parts = time.split(':');
      if (parts.length < 2) return time;

      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);

      String period = 'AM';
      if (hour >= 12) {
        period = 'PM';
        if (hour > 12) {
          hour -= 12;
        }
      } else if (hour == 0) {
        hour = 12;
      }

      String minuteStr = minute.toString().padLeft(2, '0');
      return '$hour:$minuteStr $period';
    } catch (e) {
      return time;
    }
  }
}
