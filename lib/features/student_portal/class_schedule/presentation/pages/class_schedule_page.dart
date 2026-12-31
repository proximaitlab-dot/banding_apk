import 'package:flutter/material.dart';
import '../../../../../core/i18n/app_lang.dart';
import '../../../../../core/widgets/app_back_button.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
import '../../domain/entities/class_schedule.dart';
import '../bloc/class_schedule_bloc.dart';
import '../bloc/class_schedule_event.dart';
import '../bloc/class_schedule_state.dart';
import '../widgets/class_schedule_card.dart';

class ClassSchedulePage extends StatelessWidget {
  const ClassSchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ClassScheduleBloc>()..add(GetClassSchedulesEvent()),
      child: Scaffold(
      bottomNavigationBar: const AppBottomNav(currentIndex: -1),
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text(
            'Class Schedule',
            style: TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => AppBackButton.handle(context),
          ),
        ),
        body: BlocBuilder<ClassScheduleBloc, ClassScheduleState>(
          builder: (context, state) {
            if (state is ClassScheduleLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ClassScheduleError) {
              return Center(child: Text(state.message));
            } else if (state is ClassScheduleLoaded) {
              if (state.schedules.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'No Class Schedule Found',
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
              return _ClassScheduleView(schedules: state.schedules);
            }
            return Center(child: Text(tr('no_schedules')));
          },
        ),
      ),
    );
  }
}

class _ClassScheduleView extends StatelessWidget {
  final List<ClassSchedule> schedules;

  const _ClassScheduleView({required this.schedules});

  @override
  Widget build(BuildContext context) {
    // Group schedules by day
    final Map<String, List<ClassSchedule>> groupedSchedules = {};
    for (var schedule in schedules) {
      if (!groupedSchedules.containsKey(schedule.dayName)) {
        groupedSchedules[schedule.dayName] = [];
      }
      groupedSchedules[schedule.dayName]!.add(schedule);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedSchedules.length,
      itemBuilder: (context, index) {
        final dayName = groupedSchedules.keys.elementAt(index);
        final daySchedules = groupedSchedules[dayName]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                dayName.isNotEmpty
                    ? '${dayName[0].toUpperCase()}${dayName.substring(1)}'
                    : dayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            ...daySchedules.map(
              (schedule) => ClassScheduleCard(schedule: schedule),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
