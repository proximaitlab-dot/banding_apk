import '../../domain/entities/exam_item.dart';

class ExamModel extends ExamItem {
  const ExamModel({
    required super.id,
    required super.title,
    required super.className,
    required super.subjectName,
    required super.examMode,
    required super.examDate,
    required super.startAt,
    required super.durationMinutes,
    required super.totalMarks,
    required super.passMarks,
    required super.status,
    required super.resultMode,
    required super.webUrl,
  });

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  static String _str(dynamic v) => v == null ? '' : v.toString();

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: _toInt(json['id']),
      title: _str(json['title']).isNotEmpty ? _str(json['title']) : 'Exam',
      className: _str(json['class_name']).isNotEmpty
          ? _str(json['class_name'])
          : _str(json['cl_name']),
      subjectName: _str(json['subject_name']).isNotEmpty
          ? _str(json['subject_name'])
          : _str(json['sb_name']),
      examMode: _str(json['exam_mode']),
      examDate: _str(json['exam_date']),
      startAt: _str(json['start_at']),
      durationMinutes: _toInt(json['duration_minutes']),
      totalMarks: _str(json['total_marks']),
      passMarks: _str(json['pass_marks']),
      status: _str(json['status']),
      resultMode: _str(json['result_mode']),
      webUrl: _str(json['web_url']).isNotEmpty
          ? _str(json['web_url'])
          : 'https://coachingsheba.com/my-exams',
    );
  }
}
