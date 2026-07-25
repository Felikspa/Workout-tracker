import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';
import '../../../data/database/database_helper.dart';

class MuscleFrequencyChart extends StatefulWidget {
  const MuscleFrequencyChart({super.key});

  @override
  State<MuscleFrequencyChart> createState() => _MuscleFrequencyChartState();
}

class _MuscleFrequencyChartState extends State<MuscleFrequencyChart> {
  final DatabaseHelper _db = DatabaseHelper();
  Map<MuscleGroup, int> _frequency = {};
  Map<MuscleGroup, double> _avgIntervals = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final frequency = await _db.getMuscleGroupFrequency(days: 30);
    final workouts = await _db.getWorkouts(
      startDate: DateTime.now().subtract(const Duration(days: 30)),
    );

    // Calculate average intervals
    final intervals = <MuscleGroup, List<int>>{};
    for (final workout in workouts) {
      for (final muscle in workout.muscleGroups) {
        if (muscle != MuscleGroup.rest) {
          intervals[muscle] ??= [];
        }
      }
    }

    // Calculate intervals between workouts
    for (final muscle in intervals.keys) {
      int lastDay = -100;
      final muscleIntervals = <int>[];
      for (final workout in workouts) {
        if (workout.muscleGroups.contains(muscle)) {
          final dayOfYear = workout.date.difference(DateTime(workout.date.year, 1, 1)).inDays;
          if (lastDay != -100) {
            muscleIntervals.add(dayOfYear - lastDay);
          }
          lastDay = dayOfYear;
        }
      }
      
      if (muscleIntervals.isNotEmpty) {
        _avgIntervals[muscle] = muscleIntervals.reduce((a, b) => a + b) / muscleIntervals.length;
      } else {
        _avgIntervals[muscle] = 0;
      }
    }

    setState(() {
      _frequency = frequency;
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
          Text(
            'Muscle Frequency',
            style: TextStyle(
              color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This Month',
            style: TextStyle(
              color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          if (_frequency.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No training data yet',
                  style: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                ),
              ),
            )
          else
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (_frequency.values.fold(0, (a, b) => a > b ? a : b) + 2).toDouble(),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final muscles = [
                            MuscleGroup.chest,
                            MuscleGroup.back,
                            MuscleGroup.legs,
                            MuscleGroup.shoulders,
                            MuscleGroup.arms,
                          ];
                          if (value.toInt() < muscles.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                muscles[value.toInt()].english.substring(0, 1),
                                style: TextStyle(
                                  color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barGroups: [
                    _buildBarGroup(0, _frequency[MuscleGroup.chest] ?? 0, MuscleGroup.chest),
                    _buildBarGroup(1, _frequency[MuscleGroup.back] ?? 0, MuscleGroup.back),
                    _buildBarGroup(2, _frequency[MuscleGroup.legs] ?? 0, MuscleGroup.legs),
                    _buildBarGroup(3, _frequency[MuscleGroup.shoulders] ?? 0, MuscleGroup.shoulders),
                    _buildBarGroup(4, _frequency[MuscleGroup.arms] ?? 0, MuscleGroup.arms),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          // Stats Row
          if (_frequency.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Chest', _frequency[MuscleGroup.chest] ?? 0, _avgIntervals[MuscleGroup.chest], isDark),
                _buildStatItem('Back', _frequency[MuscleGroup.back] ?? 0, _avgIntervals[MuscleGroup.back], isDark),
                _buildStatItem('Legs', _frequency[MuscleGroup.legs] ?? 0, _avgIntervals[MuscleGroup.legs], isDark),
              ],
            ),
        ],
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, int count, MuscleGroup muscle) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: count.toDouble(),
          color: AppTheme.getMuscleColor(muscle),
          width: 24,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, int count, double? avgInterval, bool isDark) {
    return Column(
      children: [
        Text(
          '$count times',
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          avgInterval != null && avgInterval > 0 
              ? '~${avgInterval.toStringAsFixed(1)}d avg' 
              : '-',
          style: TextStyle(
            color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
            fontSize: 11,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
