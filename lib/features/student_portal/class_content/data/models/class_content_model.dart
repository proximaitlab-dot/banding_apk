import '../../domain/entities/class_content_item.dart';

class ClassContentModel extends ClassContentItem {
  const ClassContentModel({
    required super.id,
    required super.title,
    required super.className,
    required super.subjectName,
    required super.batchName,
    required super.description,
    required super.openUrl,
    required super.fileType,
    required super.date,
  });

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  static String _str(dynamic v) => v == null ? '' : v.toString();

  static String _buildUrl(String link, String file) {
    if (link.isNotEmpty) return link;
    if (file.isEmpty) return '';
    if (file.startsWith('http://') || file.startsWith('https://')) return file;
    final clean = file.replaceAll('\\', '/').replaceFirst(RegExp(r'^/+'), '');
    final path = clean.startsWith('storage/') ? clean : 'storage/$clean';
    return 'https://coachingsheba.com/$path';
  }

  static String _detectType(String url) {
    final u = url.toLowerCase();
    if (u.contains('youtube.com') || u.contains('youtu.be') || u.endsWith('.mp4')) {
      return 'video';
    }
    if (u.endsWith('.pdf')) return 'pdf';
    if (u.endsWith('.png') ||
        u.endsWith('.jpg') ||
        u.endsWith('.jpeg') ||
        u.endsWith('.webp')) {
      return 'image';
    }
    if (u.isEmpty) return 'other';
    return 'link';
  }

  factory ClassContentModel.fromJson(Map<String, dynamic> json) {
    final link = _str(json['link']);
    final file = _str(json['file']).isNotEmpty
        ? _str(json['file'])
        : (_str(json['file_path']).isNotEmpty
              ? _str(json['file_path'])
              : _str(json['attachment']));
    final url = _str(json['open_url']).isNotEmpty
        ? _str(json['open_url'])
        : _buildUrl(link, file);

    return ClassContentModel(
      id: _toInt(json['id']),
      title: _str(json['title']).isNotEmpty ? _str(json['title']) : 'Content',
      className: _str(json['class_name']).isNotEmpty
          ? _str(json['class_name'])
          : _str(json['cl_name']),
      subjectName: _str(json['subject_name']).isNotEmpty
          ? _str(json['subject_name'])
          : _str(json['sb_name']),
      batchName: _str(json['batch_name']),
      description: _str(json['description']),
      openUrl: url,
      fileType: _str(json['file_type']).isNotEmpty
          ? _str(json['file_type'])
          : _detectType(url),
      date: _str(json['date']).isNotEmpty
          ? _str(json['date'])
          : _str(json['created_at']),
    );
  }
}
