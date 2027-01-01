import '../../domain/entities/homework.dart';

class HomeworkModel extends Homework {
  const HomeworkModel({
    required super.id,
    required super.title,
    required super.description,
    required super.subject,
    required super.homeworkDate,
    super.mark,
    required super.submissionStatus,
    super.submissionDate,
    super.fileUrl,
  });

  static String _extractFileUrl(Map<String, dynamic> json) {
    for (final k in const [
      'file',
      'file_url',
      'fileUrl',
      'homework_file',
      'attachment',
      'attachment_url',
      'upload',
      'upload_path',
      'document',
      'file_path',
      'url',
    ]) {
      final v = json[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    }
    return '';
  }

  factory HomeworkModel.fromJson(Map<String, dynamic> json) {
    // Check submissions to determine status
    String status = 'Pending';
    String? subDate;
    String? obtainedMark;

    if (json.containsKey('submissions') && json['submissions'] != null) {
      final submissions = json['submissions'] as List;
      if (submissions.isNotEmpty) {
        final submission = submissions
            .first; // Assuming mostly one submission per homework context?
        // Or check if user_id matches, but the API seems structured for the specific student.
        status = _normalizeSubmissionStatus(submission['is_submitted']);
        subDate = submission['submission_date'];

        // Handle mark parsing safely (it can be int or string or null)
        if (submission['mark'] != null) {
          obtainedMark = submission['mark'].toString();
        }
      }
    }

    return HomeworkModel(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      subject: json['subject'] ?? '',
      homeworkDate: json['homework_date'] ?? '',
      mark: obtainedMark,
      submissionStatus: status,
      submissionDate: subDate,
      fileUrl: _extractFileUrl(json),
    );
  }

  static String _normalizeSubmissionStatus(dynamic value) {
    if (value == null) {
      return 'Pending';
    }

    if (value is bool) {
      return value ? 'Submitted' : 'Pending';
    }

    if (value is num) {
      return value == 1 ? 'Submitted' : 'Pending';
    }

    final text = value.toString().trim().toLowerCase();
    if (text == '1' || text == 'true' || text == 'submitted') {
      return 'Submitted';
    }

    return 'Pending';
  }
}
