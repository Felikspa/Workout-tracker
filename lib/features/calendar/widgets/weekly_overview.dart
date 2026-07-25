import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/models/workout.dart';

class WeeklyOverview extends StatefulWidget {
  const WeeklyOverview({super.key});

  @override
  State<WeeklyOverview> createState() => _WeeklyOverviewState();
}

class _WeeklyOverviewState extends State<WeeklyOverview> {
  final DatabaseHelper _db = DatabaseHelper();
  List<Workout?> _weekWorkouts = List.filled(7, null);
  final List<String> _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    _loadWeekData();
  }

  Future<void> _loadWeekData() async {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    
    final workouts = await _db.getWorkouts(
      startDate: monday,
      endDate: monday.add(const Duration(days: 6)),
    );
    
    setState(() {
      _weekWorkouts = List.filled(7, null);
      for (final workout in workouts) {
        final dayIndex = workout.date.weekday - 1;
        if (dayIndex >= 0 && dayIndex < 7) {
          _weekWorkouts[dayIndex] = workout;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final todayIndex = now.weekday - 1;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This Week',
            style: TextStyle(
              color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final workout = _weekWorkouts[index];
              final isToday = index == todayIndex;
              
              return _buildDayCell(index, workout, isToday, isDark);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(int index, Workout? workout, bool isToday, bool isDark) {
    Color backgroundColor;
    String label = _dayLabels[index];
    
    if (workout == null || workout.isRestDay) {
      backgroundColor = isDark ? AppTheme.surfaceDark.withOpacity(0.5) : AppTheme.secondaryLight.withOpacity(0.5);
    } else if (workout.muscleGroups.isNotEmpty) {
      final primaryMuscle = workout.muscleGroups.first;
      backgroundColor = AppTheme.getMuscleColor(primaryMuscle);
    } else {
      backgroundColor = isDark ? AppTheme.surfaceDark : AppTheme.secondaryLight;
    }
    
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: isToday
                ? Border.all(color: AppTheme.accent, width: 2)
                : null,
          ),
          child: Center(
            child: workout != null && !workout.isRestDay
                ? Icon(
                    _getMuscleIcon(workout.muscleGroups.first),
                    color: isDark ? AppTheme.primaryDark : Colors.white,
                    size: 18,
                  )
                : Text(
                    label,
                    style: TextStyle(
                      color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  IconData _getMuscleIcon(MuscleGroup muscle) {
    switch (muscle) {
      case MuscleGroup.chest:
        return Icons.fitness_center;
      case MuscleGroup.back:
        return Icons.accessibility_new;
      case MuscleGroup.legs:
        return Icons.directions_walk;
      case MuscleGroup.shoulders:
        return Icons.pan_tool;
      case MuscleGroup.arms:
        return Icons.sports_handball;
      case MuscleGroup.rest:
        return Icons.hotel;
    }
  }
}
