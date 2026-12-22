import '../../domain/entities/student_dashboard_data.dart';
import '../../../class_schedule/data/models/class_schedule_model.dart';
import '../../../homework/data/models/homework_model.dart';

class StudentDashboardModel extends StudentDashboardData {
  const StudentDashboardModel({
    required super.message,
    required super.todayClasses,
    required super.payments,
    required super.attendances,
    required super.homeworks,
    super.studentName,
    super.studentInstituteName,
    super.studentProfilePic,
    super.studentId,
    super.className,
    required super.batches,
  });

  factory StudentDashboardModel.fromJson(Map<String, dynamic> json) {
    return StudentDashboardModel(
      message: json['message'] ?? '',
      todayClasses:
          (json['todayClasses'] as List<dynamic>?)
              ?.map((e) => ClassScheduleModel.fromJson(e))
              .toList() ??
          [],
      payments:
          (json['payments'] as List<dynamic>?)
              ?.map((e) => PaymentModel.fromJson(e))
              .toList() ??
          [],
      attendances: json['attendances'] ?? [],
      homeworks:
          (json['homeworks'] as List<dynamic>?)
              ?.map((e) => HomeworkModel.fromJson(e))
              .toList() ??
          [],
      studentName: json['studentName'],
      studentInstituteName: json['studentInstituteName'],
      studentProfilePic: json['studentProfilePic'],
      studentId: json['studentId'],
      className: json['class'],
      batches:
          (json['batches'] as List<dynamic>?)
              ?.map((e) => BatchModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PaymentModel extends Payment {
  const PaymentModel({
    super.id,
    super.instituteProfileId,
    super.branchId,
    super.transectionId,
    super.paidByUserId,
    super.batchId,
    super.runningBatchId,
    super.amount,
    super.discount,
    super.paymentMethod,
    super.transectionType,
    super.transectionCategory,
    super.paymentDate,
    super.createdAt,
    super.transectionStatus,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'],
      instituteProfileId: json['institute_profile_id'],
      branchId: json['branch_id'],
      transectionId: json['transection_id'],
      paidByUserId: json['paid_by_user_id'],
      batchId: json['batch_id'],
      runningBatchId: json['running_batch_id'],
      amount: json['amount'],
      discount: json['discount'],
      paymentMethod: json['payment_method'],
      transectionType: json['transection_type'],
      transectionCategory: json['transection_category'],
      paymentDate: json['payment_date'],
      createdAt: json['created_at'],
      transectionStatus: json['transection_status'],
    );
  }
}

class BatchModel extends Batch {
  const BatchModel({super.batchId, super.batchName, super.className});

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      batchId: json['batch_id'],
      batchName: json['batch_name'],
      className: json['class_name'],
    );
  }
}
