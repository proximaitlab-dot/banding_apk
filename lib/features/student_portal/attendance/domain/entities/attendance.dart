import 'package:equatable/equatable.dart';

class Attendance extends Equatable {
  final String date;
  final String className;
  final String batchName;
  final String status;
  final String remarks;

  const Attendance({
    required this.date,
    required this.className,
    required this.batchName,
    required this.status,
    required this.remarks,
  });

  @override
  List<Object?> get props => [date, className, batchName, status, remarks];
}
