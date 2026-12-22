import 'dart:io';
import 'package:coachingsheba/core/constants/student_route_list.dart';
import 'package:coachingsheba/core/theme/colors.dart';
import 'package:coachingsheba/core/widgets/custom_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../auth/presentation/bloc/login_bloc.dart';
import '../../../student/presentation/bloc/student_dashboard_bloc.dart';
import '../../../student/presentation/bloc/student_dashboard_state.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../class_schedule/presentation/widgets/class_schedule_card.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          sl<StudentDashboardBloc>()..add(LoadStudentDashboardData()),
      child: const StudentDashboardView(),
    );
  }
}

class StudentDashboardView extends StatelessWidget {
  const StudentDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.read<LoginBloc>().state.user;

    return CustomScaffold(
      showAppBar: false,
      showDrawer: true,
      body: BlocBuilder<StudentDashboardBloc, StudentDashboardState>(
        builder: (context, state) {
          if (state is StudentDashboardLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is StudentDashboardFailure) {
            return _ErrorView(message: state.message);
          } else if (state is StudentDashboardSuccess) {
            final data = state.data;
            // Header fixed (উপরে), footer fixed (CustomScaffold), শুধু body scroll।
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Hero(
                  name: data.studentName ?? user?.name ?? "Student",
                  studentId: data.studentId?.toString(),
                  instituteName: data.studentInstituteName,
                  className: data.className,
                  batchNames: data.batches
                      .map((b) => b.batchName ?? "N/A")
                      .toList(),
                  profilePic: data.studentProfilePic,
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      context.read<StudentDashboardBloc>().add(
                        LoadStudentDashboardData(),
                      );
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                          _sectionTitle("Quick Access"),
                          const SizedBox(height: 14),
                          _quickAccessGrid(context),

                          const SizedBox(height: 28),
                          _sectionRow(
                            "Today's Class",
                            onSeeAll: () => context.pushNamed(
                              StudentRouteList.class_schedule.name,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (data.todayClasses.isEmpty)
                            _emptyState(
                              'No classes scheduled for today',
                              Icons.calendar_today_outlined,
                            )
                          else
                            ...data.todayClasses.map(
                              (schedule) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ClassScheduleCard(schedule: schedule),
                              ),
                            ),

                          const SizedBox(height: 22),
                          _sectionRow(
                            "Today's Homework",
                            onSeeAll: () => context.push(
                              StudentRouteList.homework_history.route,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (data.homeworks.isEmpty)
                            _emptyState(
                              'No homework assigned',
                              Icons.menu_book_rounded,
                            )
                          else
                            ...data.homeworks.map(_homeworkCard),

                          const SizedBox(height: 22),
                          _sectionRow(
                            "Payments",
                            onSeeAll: () => context.push(
                              StudentRouteList.payment_history.route,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _paymentCard(data),

                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
                ],
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  // ---------- Quick access ----------
  Widget _quickAccessGrid(BuildContext context) {
    final items = <_QuickItem>[
      _QuickItem('Live Class', Icons.videocam_rounded, AppColors.danger,
          () => context.push(StudentRouteList.live_class.route)),
      _QuickItem('Recorded', Icons.play_circle_fill_rounded, AppColors.purple,
          () => context.push(StudentRouteList.record_class.route)),
      _QuickItem('My Exams', Icons.assignment_rounded, AppColors.orange,
          () => context.push(StudentRouteList.my_exams.route)),
      _QuickItem('Class Content', Icons.folder_rounded, AppColors.primary,
          () => context.push(StudentRouteList.class_content.route)),
      _QuickItem('Profile', Icons.person_rounded, AppColors.teal,
          () => context.push('/student-profile')),
      _QuickItem('Results', Icons.assignment_turned_in_rounded, AppColors.purple,
          () => context.push(StudentRouteList.result_history.route)),
      _QuickItem('Attendance', Icons.access_time_filled_rounded, AppColors.green,
          () => context.push(StudentRouteList.attendance_history.route)),
      _QuickItem('Routine', Icons.calendar_month_rounded, AppColors.primary,
          () => context.pushNamed(StudentRouteList.class_schedule.name)),
      _QuickItem('Payment', Icons.monetization_on_rounded, AppColors.orange,
          () => context.push(StudentRouteList.payment_history.route)),
      _QuickItem('Homework', Icons.menu_book_rounded, AppColors.pink,
          () => context.push(StudentRouteList.homework_history.route)),
      _QuickItem('Task Report', Icons.fact_check_rounded, AppColors.primaryDeep,
          () => context.push(StudentRouteList.class_task_report.route)),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 13,
      crossAxisSpacing: 13,
      childAspectRatio: 0.92,
      children: items.map(_quickTile).toList(),
    );
  }

  Widget _quickTile(_QuickItem it) {
    return GestureDetector(
      onTap: it.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withOpacity(0.05),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: it.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(it.icon, color: it.color, size: 24),
            ),
            const SizedBox(height: 9),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                it.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Homework ----------
  Widget _homeworkCard(dynamic homework) {
    final submitted = homework.submissionStatus == 'Submitted';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          _iconBox(Icons.assignment_outlined, AppColors.pink),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  homework.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Subject: ${homework.subject}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          _statusBadge(
            homework.submissionStatus,
            submitted ? AppColors.success : AppColors.warning,
          ),
        ],
      ),
    );
  }

  // ---------- Payment ----------
  Widget _paymentCard(dynamic data) {
    final currentMonth = DateTime.now().month;
    final currentYear = DateTime.now().year;
    dynamic payment;
    for (final p in data.payments) {
      if (p.paymentDate == null || p.paymentDate!.isEmpty) continue;
      try {
        final d = DateTime.parse(p.paymentDate!);
        if (d.month == currentMonth && d.year == currentYear) {
          payment = p;
          break;
        }
      } catch (_) {}
    }
    if (payment == null) {
      return _emptyState(
        'No payment record for this month',
        Icons.payment_outlined,
      );
    }
    final pending = payment.transectionStatus == 'pending';
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          _iconBox(Icons.account_balance_wallet_rounded, AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Month Fee',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  payment.amount ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Date: ${payment.paymentDate ?? 'N/A'}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          _statusBadge(
            (payment.transectionStatus ?? '').toString().toUpperCase(),
            pending ? AppColors.warning : AppColors.success,
          ),
        ],
      ),
    );
  }

  // ---------- Small building blocks ----------
  BoxDecoration _cardDecoration() => BoxDecoration(
    color: AppColors.card,
    borderRadius: BorderRadius.circular(18),
    boxShadow: [
      BoxShadow(
        color: AppColors.ink.withOpacity(0.05),
        blurRadius: 16,
        offset: const Offset(0, 8),
      ),
    ],
  );

  Widget _iconBox(IconData icon, Color color) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: color, size: 22),
  );

  Widget _statusBadge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: color,
      ),
    ),
  );

  Widget _sectionTitle(String t) => Text(
    t,
    style: const TextStyle(
      fontSize: 15.5,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
    ),
  );

  Widget _sectionRow(String title, {required VoidCallback onSeeAll}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _sectionTitle(title),
      GestureDetector(
        onTap: onSeeAll,
        child: const Text(
          'See All',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ),
    ],
  );

  Widget _emptyState(String message, IconData icon) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        Icon(icon, size: 44, color: const Color(0xFFCBD5E1)),
        const SizedBox(height: 10),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

// ---------- Hero header ----------
class _Hero extends StatelessWidget {
  final String name;
  final String? studentId;
  final String? instituteName;
  final String? className;
  final List<String> batchNames;
  final String? profilePic;

  const _Hero({
    required this.name,
    required this.studentId,
    required this.instituteName,
    required this.className,
    required this.batchNames,
    required this.profilePic,
  });

  ImageProvider? _avatarImage() {
    if (profilePic == null || profilePic!.isEmpty) return null;
    final p = profilePic!;
    if (p.startsWith('http')) return NetworkImage(p);
    if (p.startsWith('storage/') || p.startsWith('images/')) {
      return NetworkImage('https://coachingsheba.com/storage/$p');
    }
    return FileImage(File(p));
  }

  @override
  Widget build(BuildContext context) {
    final img = _avatarImage();
    final chips = <String>[
      if (className != null) 'Class: $className',
      ...batchNames.map((b) => 'Batch: $b'),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          10 + MediaQuery.of(context).padding.top,
          20,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // top bar
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Coaching Sheba',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Student Portal',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                _circleBtn(
                  Icons.notifications_rounded,
                  () => context.push(StudentRouteList.notifications.route),
                ),
                const SizedBox(width: 10),
                Builder(
                  builder: (ctx) => _circleBtn(
                    Icons.menu_rounded,
                    () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // profile card (glass)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.14),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white.withOpacity(0.18)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.5),
                        width: 2,
                      ),
                      image: img != null
                          ? DecorationImage(image: img, fit: BoxFit.cover)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: img == null
                        ? Text(
                            (name.isNotEmpty ? name[0] : 'S').toUpperCase(),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1D4ED8),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        if (studentId != null) ...[
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'ID: $studentId',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                          ),
                        ],
                        if (instituteName != null) ...[
                          const SizedBox(height: 9),
                          _chip('🏫 $instituteName'),
                        ],
                        if (chips.isNotEmpty) ...[
                          const SizedBox(height: 7),
                          Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: chips.map(_chip).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    ),
  );

  Widget _chip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
  );
}

// ---------- Error view ----------
class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 60),
            const SizedBox(height: 16),
            const Text(
              'Oops! Something went wrong.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: () {
                context.read<StudentDashboardBloc>().add(
                  LoadStudentDashboardData(),
                );
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QuickItem(this.title, this.icon, this.color, this.onTap);
}
