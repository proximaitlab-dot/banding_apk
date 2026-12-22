import 'package:equatable/equatable.dart';
import '../../../class_schedule/domain/entities/class_schedule.dart';
import '../../../homework/domain/entities/homework.dart';

class StudentDashboardData extends Equatable {
  final String message;
  final List<ClassSchedule> todayClasses;
  final List<Payment> payments;
  final List<dynamic> attendances;
  final List<Homework> homeworks;
  final String? studentName;
  final String? studentInstituteName;
  final String? studentProfilePic;
  final String? studentId;
  final String? className;
  final List<Batch> batches;

  const StudentDashboardData({
    required this.message,
    required this.todayClasses,
    required this.payments,
    required this.attendances,
    required this.homeworks,
    this.studentName,
    this.studentInstituteName,
    this.studentProfilePic,
    this.studentId,
    this.className,
    required this.batches,
  });

  StudentDashboardData copyWith({
    String? message,
    List<ClassSchedule>? todayClasses,
    List<Payment>? payments,
    List<dynamic>? attendances,
    List<Homework>? homeworks,
    String? studentName,
    String? studentInstituteName,
    String? studentProfilePic,
    String? studentId,
    String? className,
    List<Batch>? batches,
  }) {
    return StudentDashboardData(
      message: message ?? this.message,
      todayClasses: todayClasses ?? this.todayClasses,
      payments: payments ?? this.payments,
      attendances: attendances ?? this.attendances,
      homeworks: homeworks ?? this.homeworks,
      studentName: studentName ?? this.studentName,
      studentInstituteName: studentInstituteName ?? this.studentInstituteName,
      studentProfilePic: studentProfilePic ?? this.studentProfilePic,
      studentId: studentId ?? this.studentId,
      className: className ?? this.className,
      batches: batches ?? this.batches,
    );
  }

  @override
  List<Object?> get props => [
    message,
    todayClasses,
    payments,
    attendances,
    homeworks,
    studentName,
    studentInstituteName,
    studentProfilePic,
    studentId,
    className,
    batches,
  ];
}

class Batch extends Equatable {
  final int? batchId;
  final String? batchName;
  final String? className;

  const Batch({this.batchId, this.batchName, this.className});

  @override
  List<Object?> get props => [batchId, batchName, className];
}

class Payment extends Equatable {
  final int? id;
  final int? instituteProfileId;
  final int? branchId;
  final String? transectionId;
  final String? paidByUserId;
  final int? batchId;
  final int? runningBatchId;
  final String? amount;
  final int? discount;
  final String? paymentMethod;
  final String? transectionType;
  final String? transectionCategory;
  final String? paymentDate;
  final String? createdAt;
  final String transectionStatus;

  const Payment({
    this.id,
    this.instituteProfileId,
    this.branchId,
    this.transectionId,
    this.paidByUserId,
    this.batchId,
    this.runningBatchId,
    this.amount,
    this.discount,
    this.paymentMethod,
    this.transectionType,
    this.transectionCategory,
    this.paymentDate,
    this.createdAt,
    this.transectionStatus = '',
  });

  @override
  List<Object?> get props => [
    id,
    instituteProfileId,
    branchId,
    transectionId,
    paidByUserId,
    batchId,
    runningBatchId,
    amount,
    discount,
    paymentMethod,
    transectionType,
    transectionCategory,
    paymentDate,
    createdAt,
    transectionStatus,
  ];
}
