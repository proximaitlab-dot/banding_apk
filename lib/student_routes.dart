import 'package:coachingsheba/core/constants/student_route_list.dart';
import 'package:coachingsheba/features/student_portal/dashboard/presentation/pages/student_dashboard.dart';
import 'package:coachingsheba/features/student_portal/student/presentation/bloc/student_dashboard_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection_container.dart' as di;
import 'features/student_portal/attendance/presentation/bloc/attendance_bloc.dart';
import 'features/student_portal/attendance/presentation/pages/attendance_history_page.dart'
    show AttendanceHistoryPage;
import 'features/student_portal/class_schedule/presentation/bloc/class_schedule_bloc.dart'
    show ClassScheduleBloc;
import 'features/student_portal/class_schedule/presentation/pages/class_schedule_page.dart';
import 'features/student_portal/class_task_report/presentation/bloc/task_report_bloc.dart';
import 'features/student_portal/class_task_report/presentation/pages/class_task_report_page.dart';
import 'features/student_portal/homework/presentation/bloc/homework_bloc.dart';
import 'features/student_portal/homework/presentation/pages/homework_history_page.dart';
import 'features/student_portal/payment/presentation/bloc/payment_bloc.dart';
import 'features/student_portal/payment/presentation/pages/payment_history_page.dart';
import 'features/student_portal/live_class/presentation/pages/live_class_page.dart';
import 'features/student_portal/record_class/presentation/pages/record_class_page.dart';
import 'features/student_portal/class_content/presentation/pages/class_content_page.dart';
import 'features/student_portal/my_exams/presentation/pages/my_exams_page.dart';
import 'features/student_portal/notifications/presentation/pages/notifications_page.dart';
import 'features/student_portal/my_courses/presentation/pages/my_courses_page.dart';
import 'features/student_portal/admit_card/presentation/pages/admit_card_page.dart';
import 'features/student_portal/settings/presentation/pages/settings_page.dart';
import 'features/student_portal/result/presentation/pages/result_history_page.dart';
import 'features/student_portal/student/presentation/pages/student_profile_page.dart';

class StudentRoutes {
  // পেজ বদলের সময় কোনো ট্রানজিশন/flicker নয় — header/footer একরকম বলে
  // দেখতে fixed লাগবে, শুধু body বদলাবে।
  static GoRoute _route(
    String name,
    String path,
    Widget Function(BuildContext) child,
  ) {
    return GoRoute(
      name: name,
      path: path,
      pageBuilder: (context, state) => NoTransitionPage(
        key: state.pageKey,
        child: child(context),
      ),
    );
  }

  static List<GoRoute> routes = [
    _route(
      StudentRouteList.dashboard.name,
      StudentRouteList.dashboard.route,
      (_) => BlocProvider(
        create: (_) => di.sl<StudentDashboardBloc>(),
        child: const StudentDashboard(),
      ),
    ),
    _route(
      StudentRouteList.homework_history.name,
      StudentRouteList.homework_history.route,
      (_) => BlocProvider(
        create: (_) => di.sl<HomeworkBloc>(),
        child: const HomeworkHistoryPage(),
      ),
    ),
    _route(
      StudentRouteList.class_schedule.name,
      StudentRouteList.class_schedule.route,
      (_) => BlocProvider(
        create: (_) => di.sl<ClassScheduleBloc>(),
        child: const ClassSchedulePage(),
      ),
    ),
    _route(
      StudentRouteList.class_task_report.name,
      StudentRouteList.class_task_report.route,
      (_) => BlocProvider(
        create: (_) => di.sl<TaskReportBloc>(),
        child: const ClassTaskReportPage(),
      ),
    ),
    _route(
      StudentRouteList.attendance_history.name,
      StudentRouteList.attendance_history.route,
      (_) => BlocProvider(
        create: (_) => di.sl<AttendanceBloc>(),
        child: const AttendanceHistoryPage(),
      ),
    ),
    _route(
      StudentRouteList.payment_history.name,
      StudentRouteList.payment_history.route,
      (_) => BlocProvider(
        create: (_) => di.sl<PaymentBloc>(),
        child: const PaymentHistoryPage(),
      ),
    ),
    _route(StudentRouteList.live_class.name, StudentRouteList.live_class.route,
        (_) => const LiveClassPage()),
    _route(StudentRouteList.record_class.name,
        StudentRouteList.record_class.route, (_) => const RecordClassPage()),
    _route(StudentRouteList.class_content.name,
        StudentRouteList.class_content.route, (_) => const ClassContentPage()),
    _route(StudentRouteList.my_exams.name, StudentRouteList.my_exams.route,
        (_) => const MyExamsPage()),
    _route(StudentRouteList.notifications.name,
        StudentRouteList.notifications.route, (_) => const NotificationsPage()),
    _route(StudentRouteList.my_courses.name, StudentRouteList.my_courses.route,
        (_) => const MyCoursesPage()),
    _route(StudentRouteList.admit_card.name, StudentRouteList.admit_card.route,
        (_) => const AdmitCardPage()),
    _route(StudentRouteList.settings.name, StudentRouteList.settings.route,
        (_) => const SettingsPage()),
    _route(StudentRouteList.result_history.name,
        StudentRouteList.result_history.route, (_) => const ResultHistoryPage()),
    _route('student_profile', '/student-profile',
        (_) => const StudentProfilePage()),
  ];
}
