import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../domain/entities/homework.dart';
import '../bloc/homework_bloc.dart';
import '../bloc/homework_event.dart';
import '../bloc/homework_state.dart';

class HomeworkHistoryPage extends StatelessWidget {
  const HomeworkHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final fromDate = DateTime(now.year, now.month, 1);
    final toDate = DateTime(now.year, now.month + 1, 0);
    return BlocProvider(
      create: (_) => sl<HomeworkBloc>()
        ..add(GetHomeworkHistoryEvent(fromDate: fromDate, toDate: toDate)),
      child: Scaffold(
      drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, tr('homework')),
        bottomNavigationBar: const AppBottomNav(currentIndex: -1),
        body: const _HomeworkView(),
      ),
    );
  }
}

class _HomeworkView extends StatelessWidget {
  const _HomeworkView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeworkBloc, HomeworkState>(
      builder: (context, state) {
        if (state is HomeworkLoading || state is HomeworkInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is HomeworkError) {
          return Center(
            child: Text(state.message,
                style: const TextStyle(color: AppColors.muted)),
          );
        }
        if (state is HomeworkLoaded) {
          if (state.homeworkList.isEmpty) {
            return const _Empty(
                icon: Icons.menu_book_outlined, text: 'No homework found');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.homeworkList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _HwCard(hw: state.homeworkList[i]),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _HwCard extends StatelessWidget {
  final Homework hw;
  const _HwCard({required this.hw});

  @override
  Widget build(BuildContext context) {
    final submitted = hw.submissionStatus.toLowerCase().contains('submit');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.ink.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 48,
            decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(11)),
            child: const Icon(Icons.description_rounded,
                color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hw.title,
                    style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                if (hw.subject.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(hw.subject,
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
                SizedBox(height: 4),
                Text('${tr('due')}: ${hw.homeworkDate}',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF94A3B8))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (hw.fileUrl.isNotEmpty) ...[
                      GestureDetector(
                        onTap: () => _downloadFile(context, hw.fileUrl),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                              gradient: AppColors.buttonGradient,
                              borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.download_rounded,
                                  size: 15, color: Colors.white),
                              SizedBox(width: 6),
                              Text(tr('download'),
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          color: (submitted ? AppColors.green : AppColors.orange)
                              .withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(
                        submitted ? 'Submitted' : 'Pending',
                        style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color:
                                submitted ? AppColors.green : AppColors.orange),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Empty({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 58, color: const Color(0xFFCBD5E1)),
            const SizedBox(height: 12),
            Text(text,
                style: const TextStyle(
                    color: Color(0xFF94A3B8), fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

// হোমওয়ার্ক ফাইল ডাউনলোড — ব্রাউজার/ডাউনলোড ম্যানেজারে খোলে
Future<void> _downloadFile(BuildContext context, String url) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Download failed'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
