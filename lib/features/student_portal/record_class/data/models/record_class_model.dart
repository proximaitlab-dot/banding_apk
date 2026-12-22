import '../../domain/entities/record_class_item.dart';

class RecordClassModel extends RecordClassItem {
  const RecordClassModel({
    required super.id,
    required super.title,
    required super.className,
    required super.subjectName,
    required super.teacherName,
    required super.link,
    required super.description,
    required super.duration,
    required super.date,
  });

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  static String _str(dynamic v) => v == null ? '' : v.toString();

  factory RecordClassModel.fromJson(Map<String, dynamic> json) {
    return RecordClassModel(
      id: _toInt(json['id']),
      title: _str(json['title']).isNotEmpty ? _str(json['title']) : 'Recorded Class',
      className: _str(json['class_name']).isNotEmpty
          ? _str(json['class_name'])
          : _str(json['cl_name']),
      subjectName: _str(json['subject_name']).isNotEmpty
          ? _str(json['subject_name'])
          : _str(json['sb_name']),
      teacherName: _str(json['teacher_name']),
      link: _str(json['link']).isNotEmpty ? _str(json['link']) : _str(json['url']),
      description: _str(json['description']),
      duration: _toInt(json['duration']),
      date: _str(json['date']).isNotEmpty
          ? _str(json['date'])
          : (_str(json['record_date']).isNotEmpty
                ? _str(json['record_date'])
                : _str(json['created_at'])),
    );
  }
}
