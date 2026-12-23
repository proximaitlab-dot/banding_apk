import 'package:coachingsheba/core/constants/student_route_list.dart';
import 'package:coachingsheba/features/student_portal/dashboard/presentation/pages/student_dashboard.dart';
import 'package:coachingsheba/features/student_portal/student/presentation/bloc/student_dashboard_bloc.dart';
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
import 'features/student_portal/settings/presentation/pages/settings_page.dart';
import 'features/student_portal/result/presentation/pages/result_history_page.dart';
import 'features/student_portal/student/presentation/pages/student_profile_page.dart';

class StudentRoutes {
  static List<GoRoute> routes = [
    GoRoute(
      name: StudentRouteList.dashboard.name,
      path: StudentRouteList.dashboard.route,
      builder: (context, state) => BlocProvider(
        create: (_) => di.sl<StudentDashboardBloc>(),
        child: const StudentDashboard(),
      ),
    ),
    GoRoute(
      name: StudentRouteList.homework_history.name,
      path: StudentRouteList.homework_history.route,
      builder: (context, state) => BlocProvider(
        create: (_) => di.sl<HomeworkBloc>(),
        child: const HomeworkHistoryPage(),
      ),
    ),
    GoRoute(
      name: StudentRouteList.class_schedule.name,
      path: StudentRouteList.class_schedule.route,
      builder: (context, state) => BlocProvider(
        create: (_) => di.sl<ClassScheduleBloc>(),
        child: const ClassSchedulePage(),
      ),
    ),

    GoRoute(
      name: StudentRouteList.class_task_report.name,
      path: StudentRouteList.class_task_report.route,
      builder: (context, state) => BlocProvider(
        create: (_) => di.sl<TaskReportBloc>(),
        child: const ClassTaskReportPage(),
      ),
    ),
    GoRoute(
      name: StudentRouteList.attendance_history.name,
      path: StudentRouteList.attendance_history.route,
      builder: (context, state) => BlocProvider(
        create: (_) => di.sl<AttendanceBloc>(),
        child: const AttendanceHistoryPage(),
      ),
    ),
    GoRoute(
      name: StudentRouteList.payment_history.name,
      path: StudentRouteList.payment_history.route,
      builder: (context, state) => BlocProvider(
        create: (_) => di.sl<PaymentBloc>(),
        child: const PaymentHistoryPage(),
      ),
    ),
    GoRoute(
      name: StudentRouteList.live_class.name,
      path: StudentRouteList.live_class.route,
      builder: (context, state) => const LiveClassPage(),
    ),
    GoRoute(
      name: StudentRouteList.record_class.name,
      path: StudentRouteList.record_class.route,
      builder: (context, state) => const RecordClassPage(),
    ),
    GoRoute(
      name: StudentRouteList.class_content.name,
      path: StudentRouteList.class_content.route,
      builder: (context, state) => const ClassContentPage(),
    ),
    GoRoute(
      name: StudentRouteList.my_exams.name,
      path: StudentRouteList.my_exams.route,
      builder: (context, state) => const MyExamsPage(),
    ),
    GoRoute(
      name: StudentRouteList.notifications.name,
      path: StudentRouteList.notifications.route,
      builder: (context, state) => const NotificationsPage(),
    ),
    GoRoute(
      name: StudentRouteList.my_courses.name,
      path: StudentRouteList.my_courses.route,
      builder: (context, state) => const MyCoursesPage(),
    ),
    GoRoute(
      name: StudentRouteList.settings.name,
      path: StudentRouteList.settings.route,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      name: StudentRouteList.result_history.name,
      path: StudentRouteList.result_history.route,
      builder: (context, state) => const ResultHistoryPage(),
    ),
    GoRoute(
      name: 'student_profile',
      path: '/student-profile',
      builder: (context, state) => const StudentProfilePage(),
    ),
  ];
}
