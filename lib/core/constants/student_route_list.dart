class _RouteItem {
  final String name;
  final String route;
  const _RouteItem(this.name, this.route);
}

// ignore_for_file: constant_identifier_names

class StudentRouteList {
  static const dashboard = _RouteItem("dashboard", "/student/dashboard");

  static const class_schedule = _RouteItem(
    "student_class_schedule",
    "/student/student-class-schedule",
  );

  static const class_task_report = _RouteItem(
    "class_task_report",
    "/student/class-task-report",
  );

  static const attendance_history = _RouteItem(
    "attendance_history",
    "/student/attendance-history",
  );

  static const payment_history = _RouteItem(
    "payment_history",
    "/student/payment-history",
  );

  static const result_history = _RouteItem(
    "result_history",
    "/student/result-history",
  );

  static const homework_history = _RouteItem(
    "homework_history",
    "/student/homework-history",
  );

  static const live_class = _RouteItem(
    "live_class",
    "/student/live-class",
  );

  static const record_class = _RouteItem(
    "record_class",
    "/student/record-class",
  );

  static const class_content = _RouteItem(
    "class_content",
    "/student/class-content",
  );

  static const my_exams = _RouteItem(
    "my_exams",
    "/student/my-exams",
  );

  static const notifications = _RouteItem(
    "notifications",
    "/student/notifications",
  );

  static const my_courses = _RouteItem(
    "my_courses",
    "/student/my-courses",
  );

  static const admit_card = _RouteItem(
    "admit_card",
    "/student/admit-card",
  );

  static const settings = _RouteItem(
    "settings",
    "/student/settings",
  );
}
