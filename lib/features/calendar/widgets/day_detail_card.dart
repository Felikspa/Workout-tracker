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
    final isToday = DateUtils.isSameDay(date, DateTime.now());
    final dayFormat = DateFormat('EEEE, MMM d');
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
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
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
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
                  child: const Text(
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
            _buildStatsRow(),
          ],
          if (workouts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No workout recorded',
                  style: TextStyle(
                    color: AppTheme.textTertiary,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final workout = workouts.first;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(
          'Volume',
          '${(workout.totalVolume / 1000).toStringAsFixed(1)}k',
          Icons.fitness_center,
        ),
        _buildStatItem(
          'Sets',
          '${workout.totalSets}',
          Icons.repeat,
        ),
        _buildStatItem(
          'RPE',
          workout.averageRPE.toStringAsFixed(1),
          Icons.speed,
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.textTertiary, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textTertiary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
