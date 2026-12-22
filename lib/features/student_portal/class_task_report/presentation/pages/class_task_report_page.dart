import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/widgets/header_widget.dart';
import '../bloc/task_report_bloc.dart';
import '../bloc/task_report_event.dart';
import '../bloc/task_report_state.dart';
import 'widgets/task_report_table.dart';

class ClassTaskReportPage extends StatefulWidget {
  const ClassTaskReportPage({super.key});

  @override
  State<ClassTaskReportPage> createState() => _ClassTaskReportPageState();
}

class _ClassTaskReportPageState extends State<ClassTaskReportPage> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  late final TaskReportBloc _taskReportBloc;

  @override
  void initState() {
    super.initState();
    _taskReportBloc = sl<TaskReportBloc>();
    _taskReportBloc.add(_buildCurrentMonthEvent());
  }

  @override
  void dispose() {
    _taskReportBloc.close();
    super.dispose();
  }

  GetTaskReportEvent _buildCurrentMonthEvent() {
    return GetTaskReportEvent(month: _selectedMonth, year: _selectedYear);
  }

  void _loadTaskReport() {
    _taskReportBloc.add(_buildCurrentMonthEvent());
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TaskReportBloc>.value(
      value: _taskReportBloc,
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F7F6),
        appBar: const HeaderWidget(),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE9F6F3), Color(0xFFF7FBFA), Color(0xFFEFF4FB)],
            ),
          ),
          child: Column(
            children: [
              _buildMonthYearFilter(),
              Expanded(
                child: BlocBuilder<TaskReportBloc, TaskReportState>(
                  builder: (context, state) {
                    if (state is TaskReportLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is TaskReportLoaded) {
                      return Column(
                        children: [
                          _buildSummaryCard(state.report),
                          Expanded(
                            child: TaskReportTable(report: state.report),
                          ),
                        ],
                      );
                    }
                    if (state is TaskReportError) {
                      return _buildErrorState(context, state.message);
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: CurvedNavigationBar(
          index: 0,
          height: 60.0,
          items: const <Widget>[
            Icon(Icons.home_outlined, size: 30, color: Colors.white),
            Icon(Icons.person_outline, size: 30, color: Colors.white),
            Icon(Icons.settings_outlined, size: 30, color: Colors.white),
          ],
          color: Colors.blue,
          buttonBackgroundColor: Colors.blue,
          backgroundColor: Colors.transparent,
          animationCurve: Curves.easeInOut,
          animationDuration: const Duration(milliseconds: 300),
          onTap: (index) {
            if (index == 0) {
              context.go('/');
            } else if (index == 1) {
              context.go('/student-profile');
            } else {
              context.go('/setting-page');
            }
          },
          letIndexChange: (_) => true,
        ),
      ),
    );
  }

  Widget _buildMonthYearFilter() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD4E7E3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1B5E57),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Monthly Report',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E4240),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _selectedMonth,
                  decoration: InputDecoration(
                    labelText: 'Month',
                    fillColor: Color(0xFFF8FCFB),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Color(0xFFCFE0DD)),
                    ),
                    isDense: true,
                  ),
                  items: List.generate(12, (index) {
                    final month = index + 1;
                    return DropdownMenuItem<int>(
                      value: month,
                      child: Text(_getMonthName(month)),
                    );
                  }),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedMonth = value);
                    _loadTaskReport();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _selectedYear,
                  decoration: InputDecoration(
                    labelText: 'Year',
                    fillColor: Color(0xFFF8FCFB),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Color(0xFFCFE0DD)),
                    ),
                    isDense: true,
                  ),
                  items: List.generate(7, (index) {
                    final year = DateTime.now().year - 3 + index;
                    return DropdownMenuItem<int>(
                      value: year,
                      child: Text(year.toString()),
                    );
                  }),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedYear = value);
                    _loadTaskReport();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Showing report for ${_getMonthName(_selectedMonth)} $_selectedYear',
            style: const TextStyle(fontSize: 12, color: Color(0xFF537976)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(report) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33247A73),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ফলাফল সারসংক্ষেপ',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'মোট নম্বর: ${report.grandTotal}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'মেধা স্থান: ${report.position}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${report.position}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 56, color: Colors.orange[400]),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700], fontSize: 15),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadTaskReport,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
