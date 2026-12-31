import 'package:flutter/material.dart';
import '../../../../../core/i18n/app_lang.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../../../../core/widgets/app_back_button.dart';

/// My Courses — আপাতত UI (ডেমো ডেটা)। আসল ডেটা backend থেকে পরে আসবে।
class MyCoursesPage extends StatefulWidget {
  const MyCoursesPage({super.key});

  @override
  State<MyCoursesPage> createState() => _MyCoursesPageState();
}

class _MyCoursesPageState extends State<MyCoursesPage> {
  int _filter = 0;
  final _filters = const ['All', 'Physics', 'Math', 'Chemistry'];

  final _courses = const [
    _Course('Physics', 'All Chapters', 0.70, Icons.science_rounded, AppColors.primary),
    _Course('Mathematics', 'All Chapters', 0.60, Icons.calculate_rounded, AppColors.orange),
    _Course('Chemistry', 'All Chapters', 0.50, Icons.biotech_rounded, AppColors.purple),
    _Course('ICT', 'All Chapters', 0.40, Icons.computer_rounded, AppColors.teal),
    _Course('Biology', 'All Chapters', 0.35, Icons.eco_rounded, AppColors.green),
  ];

  @override
  Widget build(BuildContext context) {
    final visible = _filter == 0
        ? _courses
        : _courses
            .where((c) => c.name
                .toLowerCase()
                .startsWith(_filters[_filter].toLowerCase().substring(0, 4)))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: blueAppBar(
        context,
        tr('my_courses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final sel = i == _filter;
                return GestureDetector(
                  onTap: () => setState(() => _filter = i),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.buttonGradient : null,
                      color: sel ? null : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sel ? Colors.transparent : AppColors.line,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _filters[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: sel ? Colors.white : AppColors.muted,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? Center(
                    child: Text(tr('no_courses'),
                        style: TextStyle(color: AppColors.muted)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _card(visible[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _card(_Course c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  c.color,
                  Color.lerp(c.color, Colors.white, 0.28)!,
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(c.icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c.chapters,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 7),
                Text(
                  'Progress: ${(c.progress * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: c.progress,
                    minHeight: 7,
                    backgroundColor: AppColors.line,
                    valueColor: AlwaysStoppedAnimation(c.color),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _Course {
  final String name, chapters;
  final double progress;
  final IconData icon;
  final Color color;
  const _Course(this.name, this.chapters, this.progress, this.icon, this.color);
}
