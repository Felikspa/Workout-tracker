import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';
import '../../../data/models/workout.dart';
import '../../../data/database/database_helper.dart';
import 'widgets/weekly_overview.dart';
import 'widgets/muscle_recovery_radar.dart';
import 'widgets/day_detail_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Workout>> _workoutsByDate = {};
  final DatabaseHelper _db = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadWorkouts();
  }

  Future<void> _loadWorkouts() async {
    final workouts = await _db.getWorkouts();
    setState(() {
      _workoutsByDate = {};
      for (final workout in workouts) {
        final date = DateTime(
          workout.date.year,
          workout.date.month,
          workout.date.day,
        );
        _workoutsByDate[date] ??= [];
        _workoutsByDate[date]!.add(workout);
      }
    });
  }

  List<Workout> _getWorkoutsForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    return _workoutsByDate[date] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Training Calendar',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            
            // Weekly Overview
            const WeeklyOverview(),
            
            // Calendar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  defaultTextStyle: const TextStyle(color: AppTheme.textPrimary),
                  weekendTextStyle: const TextStyle(color: AppTheme.textSecondary),
                  todayDecoration: BoxDecoration(
                    border: Border.all(color: AppTheme.accent, width: 1),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(color: AppTheme.accent),
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: AppTheme.primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  leftChevronIcon: Icon(Icons.chevron_left, color: AppTheme.textPrimary),
                  rightChevronIcon: Icon(Icons.chevron_right, color: AppTheme.textPrimary),
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(color: AppTheme.textTertiary),
                  weekendStyle: TextStyle(color: AppTheme.textTertiary),
                ),
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) {
                    return _buildCalendarDay(day);
                  },
                  todayBuilder: (context, day, focusedDay) {
                    return _buildCalendarDay(day, isToday: true);
                  },
                  selectedBuilder: (context, day, focusedDay) {
                    return _buildCalendarDay(day, isSelected: true);
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Recovery Radar
            const Expanded(
              child: MuscleRecoveryRadar(),
            ),
            
            // Day Detail Card
            if (_selectedDay != null)
              DayDetailCard(
                date: _selectedDay!,
                workouts: _getWorkoutsForDay(_selectedDay!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarDay(DateTime day, {bool isToday = false, bool isSelected = false}) {
    final workouts = _getWorkoutsForDay(day);
    final hasWorkout = workouts.isNotEmpty;
    final isRest = hasWorkout && workouts.first.isRestDay;
    
    // Get primary muscle group color
    Color? backgroundColor;
    if (hasWorkout && !isRest && workouts.first.muscleGroups.isNotEmpty) {
      final primaryMuscle = workouts.first.muscleGroups.first;
      backgroundColor = AppTheme.getMuscleColor(primaryMuscle).withOpacity(0.3);
    }
    
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected 
            ? AppTheme.accent 
            : backgroundColor ?? Colors.transparent,
        shape: BoxShape.circle,
        border: isToday && !isSelected
            ? Border.all(color: AppTheme.accent, width: 1)
            : null,
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: isSelected 
                ? AppTheme.primaryDark 
                : AppTheme.textPrimary,
            fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
