import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart'; // অথবা আপনার ডাইও ক্লায়েন্ট
import '../../auth/data/datasources/auth_local_data_source.dart';

import 'data/datasources/task_report_remote_data_source.dart';
import 'data/repositories/task_report_repository_impl.dart';
import 'domain/repositories/task_report_repository.dart';
import 'domain/usecases/get_task_report.dart';
import 'presentation/bloc/task_report_bloc.dart';

class TaskReportInjector {
  static void init(GetIt sl) {
    // Bloc
    sl.registerFactory(() => TaskReportBloc(getTaskReport: sl()));

    // Use cases
    sl.registerLazySingleton(() => GetTaskReport(sl()));

    // Repository
    sl.registerLazySingleton<TaskReportRepository>(
      () => TaskReportRepositoryImpl(remoteDataSource: sl()),
    );

    // Data sources
    sl.registerLazySingleton<TaskReportRemoteDataSource>(
      () => TaskReportRemoteDataSourceImpl(
        dioClient: sl(),
        authLocalDataSource: sl<AuthLocalDataSource>(),
      ),
    );
  }
}
