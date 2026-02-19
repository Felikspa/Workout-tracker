import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';
import '../../../data/database/database_helper.dart';

class MuscleHeatmap extends StatefulWidget {
  const MuscleHeatmap({super.key});

  @override
  State<MuscleHeatmap> createState() => _MuscleHeatmapState();
}

class _MuscleHeatmapState extends State<MuscleHeatmap> {
  final DatabaseHelper _db = DatabaseHelper();
  Map<DateTime, List<MuscleGroup>> _workoutMap = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 90)); // Last 90 days

    final workouts = await _db.getWorkouts(startDate: startDate);

    final map = <DateTime, List<MuscleGroup>>{};
    for (final workout in workouts) {
      final date = DateTime(
        workout.date.year,
        workout.date.month,
        workout.date.day,
      );
      if (!workout.isRestDay) {
        map[date] = workout.muscleGroups;
      }
    }

    setState(() {
      _workoutMap = map;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Training Heatmap',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Last 12 Weeks',
            style: TextStyle(
              color: AppTheme.textTertiary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          _buildHeatmap(),
          const SizedBox(height: 12),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Less', AppTheme.surfaceDark),
              const SizedBox(width: 4),
              _buildLegendItem('', AppTheme.accent.withOpacity(0.3)),
              const SizedBox(width: 4),
              _buildLegendItem('', AppTheme.accent.withOpacity(0.6)),
              const SizedBox(width: 4),
              _buildLegendItem('', AppTheme.accent),
              const SizedBox(width: 8),
              const Text(
                'More',
                style: TextStyle(
                  color: AppTheme.textTertiary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmap() {
    final now = DateTime.now();
    final weeks = <List<DateTime>>[];
    
    // Generate 12 weeks of dates
    for (int w = 11; w >= 0; w--) {
      final weekStart = now.subtract(Duration(days: now.weekday - 1 + (w * 7)));
      final week = <DateTime>[];
      for (int d = 0; d < 7; d++) {
        week.add(weekStart.add(Duration(days: d)));
      }
      weeks.add(week);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: weeks.map((week) {
        return Expanded(
          child: Column(
            children: week.map((day) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: _getColorForDate(day),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Color _getColorForDate(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final muscles = _workoutMap[normalizedDate];

    if (muscles == null || muscles.isEmpty) {
      return AppTheme.surfaceDark;
    }

    // Color intensity based on number of muscle groups trained
    final intensity = muscles.length.clamp(1, 4);
    return AppTheme.accent.withOpacity(0.2 + (intensity * 0.2));
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        if (label.isNotEmpty)
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textTertiary,
              fontSize: 10,
            ),
          ),
      ],
    );
  }
}
