import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';
import '../../../core/utils/recovery_calculator.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/models/workout.dart';

class MuscleRecoveryRadar extends StatefulWidget {
  const MuscleRecoveryRadar({super.key});

  @override
  State<MuscleRecoveryRadar> createState() => _MuscleRecoveryRadarState();
}

class _MuscleRecoveryRadarState extends State<MuscleRecoveryRadar> {
  final DatabaseHelper _db = DatabaseHelper();
  Map<MuscleGroup, double> _recoveryData = {};
  final List<MuscleGroup> _trackedMuscles = [
    MuscleGroup.chest,
    MuscleGroup.back,
    MuscleGroup.legs,
    MuscleGroup.shoulders,
    MuscleGroup.arms,
  ];

  @override
  void initState() {
    super.initState();
    _loadRecoveryData();
  }

  Future<void> _loadRecoveryData() async {
    final workouts = await _db.getWorkouts();
    
    final recoveryData = <MuscleGroup, double>{};
    
    for (final muscle in _trackedMuscles) {
      // Find last workout for this muscle
      Workout? lastWorkout;
      for (final workout in workouts.reversed) {
        if (workout.muscleGroups.contains(muscle)) {
          lastWorkout = workout;
          break;
        }
      }
      
      if (lastWorkout != null) {
        recoveryData[muscle] = RecoveryCalculator.calculateRecoveryPercentage(
          lastTrainingDate: lastWorkout.date,
          volume: lastWorkout.totalVolume,
          averageRPE: lastWorkout.averageRPE,
          totalSets: lastWorkout.totalSets,
          muscleGroup: muscle,
        );
      } else {
        recoveryData[muscle] = 100.0; // Never trained, fully recovered
      }
    }
    
    setState(() {
      _recoveryData = recoveryData;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recovery Status',
                style: TextStyle(
                  color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                onPressed: _loadRecoveryData,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _recoveryData.isEmpty
                ? Center(
                    child: Text(
                      'Start training to see recovery data',
                      style: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                    ),
                  )
                : RadarChart(
                    RadarChartData(
                      radarShape: RadarShape.polygon,
                      radarBorderData: BorderSide(
                        color: isDark ? AppTheme.surfaceDark : AppTheme.secondaryLight,
                        width: 1,
                      ),
                      gridBorderData: BorderSide(
                        color: isDark ? AppTheme.surfaceDark : AppTheme.secondaryLight,
                        width: 0.5,
                      ),
                      tickBorderData: const BorderSide(
                        color: Colors.transparent,
                      ),
                      ticksTextStyle: const TextStyle(
                        color: Colors.transparent,
                        fontSize: 0,
                      ),
                      tickCount: 4,
                      getTitle: (index, angle) {
                        return RadarChartTitle(
                          text: _trackedMuscles[index].english,
                          angle: 0,
                          positionPercentageOffset: 0.1,
                        );
                      },
                      titleTextStyle: TextStyle(
                        color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                        fontSize: 10,
                      ),
                      titlePositionPercentageOffset: 0.2,
                      dataSets: [
                        RadarDataSet(
                          fillColor: AppTheme.accent.withOpacity(0.2),
                          borderColor: AppTheme.accent,
                          borderWidth: 2,
                          entryRadius: 3,
                          dataEntries: _trackedMuscles.map((muscle) {
                            final value = _recoveryData[muscle] ?? 0;
                            return RadarEntry(value: value);
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: _trackedMuscles.map((muscle) {
              final recovery = _recoveryData[muscle] ?? 0;
              final status = RecoveryCalculator.getRecoveryStatus(recovery);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppTheme.getMuscleColor(muscle),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${muscle.english}: ${recovery.toInt()}%',
                    style: TextStyle(
                      color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                      fontSize: 11,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
