import '../../../../../core/utils/typedef.dart';
import '../entities/student_dashboard_data.dart';
import '../entities/student_profile.dart';

abstract class StudentRepository {
  ResultFuture<StudentDashboardData> getDashboardData();
  ResultFuture<StudentProfile> getStudentProfile();
  ResultFuture<StudentProfile> updateStudentProfile(
    Map<String, dynamic> payload,
  );
}
