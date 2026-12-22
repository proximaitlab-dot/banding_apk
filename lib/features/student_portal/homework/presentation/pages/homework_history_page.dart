import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_back_button.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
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
      create: (_) =>
          sl<HomeworkBloc>()
            ..add(GetHomeworkHistoryEvent(fromDate: fromDate, toDate: toDate)),
      child: const HomeworkHistoryView(),
    );
  }
}

class HomeworkHistoryView extends StatefulWidget {
  const HomeworkHistoryView({super.key});

  @override
  State<HomeworkHistoryView> createState() => _HomeworkHistoryViewState();
}

class _HomeworkHistoryViewState extends State<HomeworkHistoryView> {
  int? _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  void _loadHomeworkHistory() {
    DateTime? fromDate;
    DateTime? toDate;

    if (_selectedMonth != null) {
      fromDate = DateTime(_selectedYear, _selectedMonth!, 1);
      toDate = DateTime(_selectedYear, _selectedMonth! + 1, 0);
    }

    context.read<HomeworkBloc>().add(
      GetHomeworkHistoryEvent(fromDate: fromDate, toDate: toDate),
    );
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
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(),
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Homework History',
          style: TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => AppBackButton.handle(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadHomeworkHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildMonthYearFilter(),
          Expanded(
            child: BlocBuilder<HomeworkBloc, HomeworkState>(
              builder: (context, state) {
                if (state is HomeworkLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is HomeworkError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          state.message,
                          style: TextStyle(color: Colors.red[400]),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadHomeworkHistory,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                } else if (state is HomeworkLoaded) {
                  if (state.homeworkList.isEmpty) {
                    return _buildEmptyState();
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.homeworkList.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildHomeworkCard(state.homeworkList[index]);
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthYearFilter() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter by month & year',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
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
                    setState(() => _selectedMonth = value);
                    _loadHomeworkHistory();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _selectedYear,
                  decoration: InputDecoration(
                    labelText: 'Year',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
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
                    _loadHomeworkHistory();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _selectedMonth = null;
                  _selectedYear = DateTime.now().year;
                });
                _loadHomeworkHistory();
              },
              child: const Text('Clear filter'),
            ),
          ),
          if (_selectedMonth != null) ...[
            const SizedBox(height: 8),
            Text(
              'Searching for ${_getMonthName(_selectedMonth!)} $_selectedYear',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No homework records found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeworkCard(Homework homework) {
    bool isSubmitted = homework.submissionStatus.toLowerCase() == 'submitted';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    homework.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                _buildStatusChip(homework.submissionStatus),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              homework.subject,
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            if (homework.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                homework.description,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assigned Date',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          homework.homeworkDate,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (isSubmitted && homework.mark != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Marks',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        homework.mark ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    bool isSubmitted = status.toLowerCase() == 'submitted';
    Color color = isSubmitted ? const Color(0xFF22C55E) : Colors.orange;
    String label = isSubmitted ? 'SUBMITTED' : 'PENDING';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
