import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/utils/typedef.dart';
import '../entities/student_dashboard_data.dart';
import '../repositories/student_repository.dart';

class GetStudentDashboardData {
  final StudentRepository repository;

  GetStudentDashboardData(this.repository);

  ResultFuture<StudentDashboardData> call() async {
    return await repository.getDashboardData();
  }
}
