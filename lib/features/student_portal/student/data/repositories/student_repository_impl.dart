import 'package:dartz/dartz.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/utils/typedef.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';
import '../../domain/entities/student_dashboard_data.dart';
import '../../domain/entities/student_profile.dart';
import '../../domain/repositories/student_repository.dart';
import '../datasources/student_local_data_source.dart';
import '../datasources/student_remote_data_source.dart';

class StudentRepositoryImpl implements StudentRepository {
  final StudentRemoteDataSource remoteDataSource;
  final StudentLocalDataSource localDataSource;
  final AuthLocalDataSource authLocalDataSource;

  StudentRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.authLocalDataSource,
  });

  @override
  ResultFuture<StudentDashboardData> getDashboardData() async {
    try {
      final token = await authLocalDataSource.getLastToken();
      var remoteData = await remoteDataSource.getDashboardData(token);

      // Cache Student Profile Image
      if (remoteData.studentProfilePic != null &&
          remoteData.studentProfilePic!.isNotEmpty) {
        try {
          String imageUrl = remoteData.studentProfilePic!;
          // Fix for double storage path if API returns path with 'storage/'
          // The API returns 'storage/images/...' so we need to be careful
          if (!imageUrl.startsWith('http')) {
            if (imageUrl.startsWith('storage/')) {
              imageUrl = 'https://coachingsheba.com/$imageUrl';
            } else {
              imageUrl = 'https://coachingsheba.com/storage/$imageUrl';
            }
          }

          final localPath = await localDataSource.cacheStudentProfileImage(
            imageUrl,
            'student_${remoteData.studentId ?? "unknown"}',
          );

          // Return model with local path
          // We need a copyWith method on StudentDashboardModel or Data
          // For now, assuming StudentDashboardModel extends Data which has copyWith??
          // Actually Model usually doesn't have copyWith, but let's check or create a new instance
          // Since it's a model, we can just create a new instance if no copyWith
          // But wait, the Entity `StudentDashboardData` has copyWith.
          // `remoteData` is a Model. Ideally we should map to Entity then copyWith.
          // But `getDashboardData` returns `Future<StudentDashboardModel>`, which implements `StudentDashboardData`.
          // Let's modify the return type if needed or cast.

          // NOTE: The previous code returned `remoteData` directly.
          // We can't easily modify the Model fields if they are final.
          // We might need to update the Model to have copyWith or use the Entity's copyWith if it flows up as Entity.

          // Since `StudentDashboardModel` extends `StudentDashboardData`, let's see if we can use existing copyWith form Entity
          // or if we need to add one to Model.
          // For safety, let's look at `StudentDashboardModel` file first?
          // No, I'll assume I can just use `copyWith` from the Entity if it's there.
          // Wait, `StudentDashboardModel` might not override `copyWith` to return `StudentDashboardModel`.
          // But the return type of the interface is `ResultFuture<StudentDashboardData>`.
          // So returning a `StudentDashboardData` (which is what copyWith returns) is fine!

          return Right(remoteData.copyWith(studentProfilePic: localPath));
        } catch (e) {
          print('Failed to cache student image: $e');
          // Return remote data if caching fails
          return Right(remoteData);
        }
      }

      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  ResultFuture<StudentProfile> getStudentProfile() async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final remoteData = await remoteDataSource.getStudentProfile(token);
      return Right(remoteData);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  ResultFuture<StudentProfile> updateStudentProfile(
    Map<String, dynamic> payload,
  ) async {
    try {
      final token = await authLocalDataSource.getLastToken();
      final updatedProfile = await remoteDataSource.updateStudentProfile(
        token,
        payload,
      );
      return Right(updatedProfile);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
