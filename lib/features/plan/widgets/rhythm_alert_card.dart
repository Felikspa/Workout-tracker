import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';

class RhythmAlertCard extends StatelessWidget {
  final MuscleGroup muscle;
  final int days;

  const RhythmAlertCard({
    super.key,
    required this.muscle,
    required this.days,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getMuscleColor(muscle).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getMuscleColor(muscle).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.getMuscleColor(muscle).withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getMuscleIcon(muscle),
              color: AppTheme.getMuscleColor(muscle),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No ${muscle.english} training',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'It has been $days days since your last ${muscle.english.toLowerCase()} session',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$days d',
            style: TextStyle(
              color: AppTheme.getMuscleColor(muscle),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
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
