import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../features/student_portal/payment/data/datasources/data_source_interface.dart';
import '../../features/student_portal/payment/data/datasources/payment_remote_data_source.dart';
import '../../features/student_portal/payment/data/repositories/payment_repository_impl.dart';
import '../../features/student_portal/payment/domain/repositories/payment_repository.dart';
import '../../features/student_portal/payment/domain/usecases/get_payment_history.dart';
import '../../features/student_portal/payment/presentation/bloc/payment_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/student_portal/result/data/datasources/result_remote_data_source.dart';
import '../../features/student_portal/result/data/repositories/result_repository_impl.dart';
import '../../features/student_portal/result/domain/repositories/result_repository.dart';
import '../../features/student_portal/result/domain/usecases/get_result_history.dart';
import '../../features/student_portal/result/presentation/bloc/result_bloc.dart';
import '../../features/student_portal/homework/data/datasources/homework_remote_data_source.dart';
import '../../features/student_portal/homework/data/repositories/homework_repository_impl.dart';
import '../../features/student_portal/homework/domain/repositories/homework_repository.dart';
import '../../features/student_portal/homework/domain/usecases/get_homework_history.dart';
import '../../features/student_portal/homework/presentation/bloc/homework_bloc.dart';
import 'package:dio/dio.dart';
import '../../features/student_portal/student/data/datasources/student_remote_data_source.dart';
import '../../features/student_portal/student/data/datasources/student_local_data_source.dart';
import '../../features/student_portal/student/data/repositories/student_repository_impl.dart';
import '../../features/student_portal/student/domain/repositories/student_repository.dart';

import '../../features/student_portal/student/domain/usecases/get_student_dashboard_data.dart';
import '../../features/student_portal/class_schedule/data/datasources/class_schedule_remote_data_source.dart';
import '../../features/student_portal/class_schedule/data/repositories/class_schedule_repository_impl.dart';
import '../../features/student_portal/class_schedule/domain/repositories/class_schedule_repository.dart';
import '../../features/student_portal/class_schedule/domain/usecases/get_class_schedules.dart';
import '../../features/student_portal/class_schedule/presentation/bloc/class_schedule_bloc.dart';
import '../../features/student_portal/attendance/data/datasources/attendance_remote_data_source.dart';
import '../../features/student_portal/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/student_portal/attendance/domain/repositories/attendance_repository.dart';
import '../../features/student_portal/attendance/domain/usecases/get_attendance_history.dart';
import '../../features/student_portal/attendance/presentation/bloc/attendance_bloc.dart';
import '../../features/student_portal/student/presentation/bloc/student_dashboard_bloc.dart';
import '../../features/student_portal/student/presentation/bloc/student_profile/student_profile_bloc.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/home/domain/usecases/get_current_user.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_user.dart';
import '../../features/auth/presentation/bloc/login_bloc.dart';
import '../network/dio_client.dart';
import '../theme/theme_cubit.dart';

import '../../features/student_portal/class_task_report/task_report_injector.dart';
import '../../features/student_portal/live_class/data/datasources/live_class_remote_data_source.dart';
import '../../features/student_portal/live_class/data/repositories/live_class_repository_impl.dart';
import '../../features/student_portal/live_class/domain/repositories/live_class_repository.dart';
import '../../features/student_portal/live_class/domain/usecases/get_live_classes.dart';
import '../../features/student_portal/live_class/presentation/bloc/live_class_bloc.dart';
import '../../features/student_portal/record_class/data/datasources/record_class_remote_data_source.dart';
import '../../features/student_portal/record_class/data/repositories/record_class_repository_impl.dart';
import '../../features/student_portal/record_class/domain/repositories/record_class_repository.dart';
import '../../features/student_portal/record_class/domain/usecases/get_record_classes.dart';
import '../../features/student_portal/record_class/presentation/bloc/record_class_bloc.dart';
import '../../features/student_portal/class_content/data/datasources/class_content_remote_data_source.dart';
import '../../features/student_portal/class_content/data/repositories/class_content_repository_impl.dart';
import '../../features/student_portal/class_content/domain/repositories/class_content_repository.dart';
import '../../features/student_portal/class_content/domain/usecases/get_class_contents.dart';
import '../../features/student_portal/class_content/presentation/bloc/class_content_bloc.dart';
import '../../features/student_portal/my_exams/data/datasources/exam_remote_data_source.dart';
import '../../features/student_portal/my_exams/data/repositories/exam_repository_impl.dart';
import '../../features/student_portal/my_exams/domain/repositories/exam_repository.dart';
import '../../features/student_portal/my_exams/domain/usecases/get_my_exams.dart';
import '../../features/student_portal/my_exams/presentation/bloc/exam_bloc.dart';
import '../../features/student_portal/notifications/data/datasources/notification_remote_data_source.dart';
import '../../features/student_portal/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/student_portal/notifications/domain/repositories/notification_repository.dart';
import '../../features/student_portal/notifications/domain/usecases/get_notifications.dart';
import '../../features/student_portal/notifications/presentation/bloc/notification_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Bloc
  // Class Schedule
  sl.registerFactory(() => ClassScheduleBloc(getClassSchedules: sl()));
  sl.registerFactory(() => AttendanceBloc(getAttendanceHistory: sl()));

  // Auth
  sl.registerFactory(() => LoginBloc(sl(), sl()));
  sl.registerFactory(() => ThemeCubit(sharedPreferences: sl()));

  // UseCase
  // Class Schedule
  sl.registerLazySingleton(() => GetClassSchedules(sl()));
  sl.registerLazySingleton(() => GetAttendanceHistory(sl()));

  // Auth
  sl.registerLazySingleton(() => LoginUser(sl()));

  // Repository
  // Class Schedule
  sl.registerLazySingleton<ClassScheduleRepository>(
    () => ClassScheduleRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(remoteDataSource: sl()),
  );

  // Auth
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );

  // Data Sources
  // Class Schedule
  sl.registerLazySingleton<ClassScheduleRemoteDataSource>(
    () =>
        ClassScheduleRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );

  // Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      secureStorage: sl(),
      sharedPreferences: sl(),
      dio: sl(),
    ),
  );

  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => const FlutterSecureStorage());

  // Dio
  sl.registerLazySingleton<Dio>(() => DioClient.create());

  // Student Feature
  // Bloc
  sl.registerFactory(() => StudentDashboardBloc(getStudentDashboardData: sl()));
  sl.registerFactory(() => StudentProfileBloc(repository: sl()));
  // UseCase
  sl.registerLazySingleton(() => GetStudentDashboardData(sl()));
  // Repository

  // Attendance
  sl.registerLazySingleton<AttendanceRemoteDataSource>(
    () => AttendanceRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );
  // Data Sources
  sl.registerLazySingleton<StudentRemoteDataSource>(
    () => StudentRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<StudentLocalDataSource>(
    () => StudentLocalDataSourceImpl(sharedPreferences: sl(), dio: sl()),
  );

  // Repository
  sl.registerLazySingleton<StudentRepository>(
    () => StudentRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      authLocalDataSource: sl(),
    ),
  );
  sl.registerFactory(() => PaymentBloc(getPaymentHistory: sl()));
  // UseCase
  sl.registerLazySingleton(() => GetPaymentHistory(sl()));
  // Repository
  sl.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(remoteDataSource: sl()),
  );
  // Data Sources
  sl.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );

  // Result Feature
  // Bloc
  sl.registerFactory(() => ResultBloc(getResultHistory: sl()));
  // UseCase
  sl.registerLazySingleton(() => GetResultHistory(sl()));
  // Repository
  sl.registerLazySingleton<ResultRepository>(
    () => ResultRepositoryImpl(remoteDataSource: sl()),
  );
  // Data Sources
  sl.registerLazySingleton<ResultRemoteDataSource>(
    () =>
        ResultRemoteDataSourceImpl(dioClient: sl(), authLocalDataSource: sl()),
  );

  // Homework Feature
  // Bloc
  sl.registerFactory(() => HomeworkBloc(getHomeworkHistory: sl()));
  // UseCase
  sl.registerLazySingleton(() => GetHomeworkHistory(sl()));
  // Repository
  sl.registerLazySingleton<HomeworkRepository>(
    () => HomeworkRepositoryImpl(remoteDataSource: sl()),
  );
  // Data Sources
  sl.registerLazySingleton<HomeworkRemoteDataSource>(
    () => HomeworkRemoteDataSourceImpl(
      dioClient: sl(),
      authLocalDataSource: sl(),
    ),
  );

  // Live Class Feature
  sl.registerFactory(() => LiveClassBloc(getLiveClasses: sl()));
  sl.registerLazySingleton(() => GetLiveClasses(sl()));
  sl.registerLazySingleton<LiveClassRepository>(
    () => LiveClassRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LiveClassRemoteDataSource>(
    () => LiveClassRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );

  // Record Class Feature
  sl.registerFactory(() => RecordClassBloc(getRecordClasses: sl()));
  sl.registerLazySingleton(() => GetRecordClasses(sl()));
  sl.registerLazySingleton<RecordClassRepository>(
    () => RecordClassRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<RecordClassRemoteDataSource>(
    () => RecordClassRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );

  // Class Content Feature
  sl.registerFactory(() => ClassContentBloc(getClassContents: sl()));
  sl.registerLazySingleton(() => GetClassContents(sl()));
  sl.registerLazySingleton<ClassContentRepository>(
    () => ClassContentRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ClassContentRemoteDataSource>(
    () => ClassContentRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );

  // My Exams Feature
  sl.registerFactory(() => ExamBloc(getMyExams: sl()));
  sl.registerLazySingleton(() => GetMyExams(sl()));
  sl.registerLazySingleton<ExamRepository>(
    () => ExamRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ExamRemoteDataSource>(
    () => ExamRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );

  // Notifications Feature
  sl.registerFactory(() => NotificationBloc(getNotifications: sl()));
  sl.registerLazySingleton(() => GetNotifications(sl()));
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(dio: sl(), authLocalDataSource: sl()),
  );

  // Home Feature
  sl.registerFactory(() => HomeBloc(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));

  TaskReportInjector.init(sl); // টাস্ক রিপোর্ট ফিচারের DI
}
