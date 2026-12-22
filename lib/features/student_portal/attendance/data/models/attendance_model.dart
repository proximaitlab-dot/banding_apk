import '../../domain/entities/attendance.dart';

class AttendanceModel extends Attendance {
  const AttendanceModel({
    required super.date,
    required super.className,
    required super.batchName,
    required super.status,
    required super.remarks,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    String status = 'Unknown';
    if (json['present_status'] == 1) {
      status = 'Present';
    } else if (json['absent_status'] == 1) {
      status = 'Absent';
    }

    return AttendanceModel(
      date: json['date'] ?? '',
      className: json['class']?.toString() ?? 'N/A',
      batchName: json['batch']?.toString() ?? 'N/A',
      status: status,
      remarks: json['comment']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'class_name': className,
      'batch_name': batchName,
      'status': status,
      'remarks': remarks,
    };
  }
}
