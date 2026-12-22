import '../../domain/entities/subject_mark.dart';

class SubjectMarkModel extends SubjectMark {
  const SubjectMarkModel({
    required super.subjectName,
    required super.dailyMarks,
    required super.totalSubjectMark,
  });

  factory SubjectMarkModel.fromJson(Map<String, dynamic> json) {
    final rawDailyMarks = json['daily_marks'] is Map<String, dynamic>
        ? json['daily_marks'] as Map<String, dynamic>
        : <String, dynamic>{};

    final parsedEntries = <MapEntry<String, String>>[];
    for (final entry in rawDailyMarks.entries) {
      final day = int.tryParse(entry.key.trim());
      if (day == null || day < 1 || day > 31) {
        continue;
      }

      parsedEntries.add(
        MapEntry(day.toString(), entry.value?.toString().trim() ?? ''),
      );
    }

    parsedEntries.sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

    final marksMap = <String, String>{
      for (final e in parsedEntries) e.key: e.value,
    };

    return SubjectMarkModel(
      subjectName: json['subject_name'] ?? '',
      dailyMarks: marksMap,
      totalSubjectMark: int.tryParse('${json['total'] ?? 0}') ?? 0,
    );
  }
}
