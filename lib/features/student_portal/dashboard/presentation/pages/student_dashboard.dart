import 'package:coachingsheba/core/constants/student_route_list.dart';
import 'package:coachingsheba/core/theme/colors.dart';
import 'package:coachingsheba/core/widgets/custom_scaffold.dart';
import 'package:coachingsheba/core/widgets/server_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../auth/presentation/bloc/login_bloc.dart';
import '../../../class_schedule/domain/entities/class_schedule.dart';
import '../../../homework/domain/entities/homework.dart';
import '../../../notifications/presentation/bloc/notification_bloc.dart';
import '../../../notifications/presentation/bloc/notification_event.dart';
import '../../../notifications/presentation/bloc/notification_state.dart';
import '../../../student/presentation/bloc/student_dashboard_bloc.dart';
import '../../../student/presentation/bloc/student_dashboard_state.dart';
import '../../../../../core/di/injection_container.dart';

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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: CustomScaffold(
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
              final name = data.studentName ?? user?.name ?? 'Student';
              final cls = data.className ?? '';
              final batch = data.batches.isNotEmpty
                  ? (data.batches.first.batchName ?? '')
                  : '';
              final institute = data.studentInstituteName ?? '';
              final pic = data.studentProfilePic ?? '';

              return Column(
                children: [
                  const _TopBar(),
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async => context
                          .read<StudentDashboardBloc>()
                          .add(LoadStudentDashboardData()),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        children: [
                          _ProfileCard(
                            name: name,
                            cls: cls,
                            batch: batch,
                            institute: institute,
                            pic: pic,
                          ),
                          const SizedBox(height: 16),
                          const _Banner(),
                          const SizedBox(height: 18),
                          _grid(context),
                          _todaySection(context, data.todayClasses),
                          _homeworkSection(context, data.homeworks),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget _grid(BuildContext context) {
    final items = <_Tile>[
      _Tile('Live Class', Icons.play_circle_fill_rounded, AppColors.primary,
          () => context.push(StudentRouteList.live_class.route)),
      _Tile('My Courses', Icons.menu_book_rounded, AppColors.primary,
          () => context.push(StudentRouteList.my_courses.route)),
      _Tile('Recorded', Icons.play_circle_outline_rounded, AppColors.teal,
          () => context.push(StudentRouteList.record_class.route)),
      _Tile('Attendance', Icons.event_available_rounded, AppColors.primary,
          () => context.push(StudentRouteList.attendance_history.route)),
      _Tile('Homework', Icons.assignment_turned_in_rounded, AppColors.primary,
          () => context.push(StudentRouteList.homework_history.route)),
      _Tile('Results', Icons.bar_chart_rounded, AppColors.purple,
          () => context.push(StudentRouteList.result_history.route)),
      _Tile('Notices', Icons.notifications_rounded, AppColors.orange,
          () => context.push(StudentRouteList.notifications.route)),
      _Tile('Payment', Icons.credit_card_rounded, AppColors.primary,
          () => context.push(StudentRouteList.payment_history.route)),
      _Tile('Profile', Icons.person_rounded, AppColors.primary,
          () => context.push('/student-profile')),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 0.98,
      children: items.map((it) => _tile(it)).toList(),
    );
  }

  Widget _tile(_Tile it) {
    return GestureDetector(
      onTap: it.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: it.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(it.icon, color: it.color, size: 26),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                it.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Home sections ----------------
Widget _sectionHeader(String title, VoidCallback onSeeAll) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink)),
          const Spacer(),
          GestureDetector(
            onTap: onSeeAll,
            child: const Text('See All',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _todaySection(BuildContext context, List<ClassSchedule> classes) {
    if (classes.isEmpty) return const SizedBox.shrink();
    final show = classes.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader("Today's Class",
            () => context.push(StudentRouteList.class_schedule.route)),
        ...show.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(11)),
                    child: const Icon(Icons.menu_book_rounded,
                        color: AppColors.primary, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.subjectName.isNotEmpty ? c.subjectName : 'Class',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink),
                        ),
                        if (c.room.isNotEmpty || c.teacherName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            [c.teacherName, c.room]
                                .where((e) => e.isNotEmpty)
                                .join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 11.5, color: AppColors.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (c.startTime.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(c.startTime,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                    ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _homeworkSection(BuildContext context, List<Homework> homeworks) {
    if (homeworks.isEmpty) return const SizedBox.shrink();
    final show = homeworks.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Homework',
            () => context.push(StudentRouteList.homework_history.route)),
        ...show.map((h) {
          final submitted =
              h.submissionStatus.toLowerCase().contains('submit');
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                      color: AppColors.orange.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.description_rounded,
                      color: AppColors.orange, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                      if (h.subject.isNotEmpty || h.homeworkDate.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          [h.subject, if (h.homeworkDate.isNotEmpty) 'Due: ${h.homeworkDate}']
                              .where((e) => e.isNotEmpty)
                              .join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11.5, color: AppColors.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                      color: (submitted ? AppColors.green : AppColors.orange)
                          .withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(submitted ? 'Done' : 'Due',
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color:
                              submitted ? AppColors.green : AppColors.orange)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

// ---------------- Top bar (fixed) ----------------
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        child: Row(
          children: [
            Builder(
              builder: (ctx) => _iconBtn(
                Icons.menu_rounded,
                () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const ServerLogo(size: 26),
            ),
            const SizedBox(width: 9),
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Coaching',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text: 'Sheba',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            BlocProvider(
              create: (_) => sl<NotificationBloc>()..add(LoadNotifications()),
              child: BlocBuilder<NotificationBloc, NotificationState>(
                builder: (context, nState) {
                  int count = 0;
                  if (nState is NotificationLoaded) {
                    count = nState.items.where((e) => !e.isRead).length;
                  }
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _iconBtn(
                        Icons.notifications_rounded,
                        () => context
                            .push(StudentRouteList.notifications.route),
                      ),
                      if (count > 0)
                        Positioned(
                          right: 2,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                                minWidth: 16, minHeight: 16),
                            child: Text(
                              count > 99 ? '99+' : '$count',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      );
}

// ---------------- Profile card ----------------
class _ProfileCard extends StatelessWidget {
  final String name, cls, batch, institute, pic;
  const _ProfileCard({
    required this.name,
    required this.cls,
    required this.batch,
    required this.institute,
    required this.pic,
  });

  @override
  Widget build(BuildContext context) {
    final meta = <String>[
      if (cls.isNotEmpty) 'Class: $cls',
      if (batch.isNotEmpty) 'Batch: $batch',
    ].join('  |  ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _avatar(),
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
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    meta,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                  ),
                ],
                if (institute.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Institute: $institute',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar() {
    final hasImg = pic.startsWith('http');
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        image: hasImg
            ? DecorationImage(image: NetworkImage(pic), fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: hasImg
          ? null
          : Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'S',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
    );
  }
}

// ---------------- Banner ----------------
class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dream Big...',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Prepare Well...',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Learn • Practice • Excel',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // ডান পাশের illustration — assets/images/banner.png দিলে বসবে,
          // না থাকলে সুন্দর fallback আইকন।
          SizedBox(
            width: 92,
            height: 78,
            child: Image.asset(
              'assets/images/banner.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.auto_stories_rounded,
                    color: Colors.white, size: 34),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  _Tile(this.title, this.icon, this.color, this.onTap);
}

// ---------------- Error ----------------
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
            const Icon(Icons.error_outline_rounded,
                color: AppColors.danger, size: 56),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => context
                  .read<StudentDashboardBloc>()
                  .add(LoadStudentDashboardData()),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
