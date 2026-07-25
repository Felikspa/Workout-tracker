import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/models/workout.dart';

class DayDetailCard extends StatelessWidget {
  final DateTime date;
  final List<Workout> workouts;

  const DayDetailCard({
    super.key,
    required this.date,
    required this.workouts,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    final dayFormat = DateFormat('EEEE, MMM d');
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
        border: isToday ? Border.all(color: AppTheme.accent, width: 1) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? 'Today' : dayFormat.format(date),
                    style: TextStyle(
                      color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (workouts.isNotEmpty && !workouts.first.isRestDay)
                    Text(
                      workouts.first.muscleGroups.map((m) => m.english).join(' + '),
                      style: TextStyle(
                        color: AppTheme.getMuscleColor(workouts.first.muscleGroups.first),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
              if (isToday && workouts.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Rest Day',
                    style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          if (workouts.isNotEmpty && !workouts.first.isRestDay) ...[
            const SizedBox(height: 16),
            _buildStatsRow(isDark),
          ],
          if (workouts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No workout recorded',
                  style: TextStyle(
                    color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isDark) {
    final workout = workouts.first;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(
          'Volume',
          '${(workout.totalVolume / 1000).toStringAsFixed(1)}k',
          Icons.fitness_center,
          isDark,
        ),
        _buildStatItem(
          'Sets',
          '${workout.totalSets}',
          Icons.repeat,
          isDark,
        ),
        _buildStatItem(
          'RPE',
          workout.averageRPE.toStringAsFixed(1),
          Icons.speed,
          isDark,
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, bool isDark) {
    return Column(
      children: [
        Icon(icon, color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
