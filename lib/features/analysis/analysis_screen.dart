import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';
import '../../../core/utils/recovery_calculator.dart';
import '../../../data/database/database_helper.dart';
import '../../../data/models/workout.dart';
import 'widgets/muscle_frequency_chart.dart';
import 'widgets/muscle_heatmap.dart';
import 'widgets/structure_score_card.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  Map<MuscleGroup, int> _muscleFrequency = {};
  List<Workout> _recentWorkouts = [];
  int _totalScore = 0;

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

    // Calculate structure score
    final score = _calculateStructureScore(workouts);

    setState(() {
      _muscleFrequency = frequency;
      _recentWorkouts = workouts;
      _totalScore = score;
    });
  }

  int _calculateStructureScore(List<Workout> workouts) {
    if (workouts.isEmpty) return 0;

    int score = 0;

    // 1. Frequency合理性 (25分)
    final frequency = <MuscleGroup, int>{};
    for (final workout in workouts) {
      for (final muscle in workout.muscleGroups) {
        if (muscle != MuscleGroup.rest) {
          frequency[muscle] = (frequency[muscle] ?? 0) + 1;
        }
      }
    }
    
    // Check if each muscle is trained 2-4 times per month (optimal)
    int frequencyScore = 0;
    for (final muscle in [MuscleGroup.chest, MuscleGroup.back, MuscleGroup.legs]) {
      final count = frequency[muscle] ?? 0;
      if (count >= 2 && count <= 4) {
        frequencyScore += 8;
      } else if (count > 0) {
        frequencyScore += 4;
      }
    }
    score += frequencyScore.clamp(0, 25);

    // 2. 强度波动稳定性 (25分)
    double avgRPE = 0;
    if (workouts.isNotEmpty) {
      avgRPE = workouts.fold(0.0, (sum, w) => sum + w.averageRPE) / workouts.length;
    }
    // Optimal RPE is around 7-8
    if (avgRPE >= 7 && avgRPE <= 8.5) {
      score += 25;
    } else if (avgRPE >= 6 && avgRPE <= 9) {
      score += 15;
    } else if (avgRPE > 0) {
      score += 5;
    }

    // 3. 恢复匹配度 (25分)
    // Check if there's adequate rest between same muscle groups
    int recoveryScore = 25;
    for (final muscle in [MuscleGroup.chest, MuscleGroup.back, MuscleGroup.legs]) {
      int daysBetween = 100;
      int lastDay = -100;
      for (int i = 0; i < workouts.length; i++) {
        if (workouts[i].muscleGroups.contains(muscle)) {
          final dayOfYear = workouts[i].date.difference(DateTime(workouts[i].date.year, 1, 1)).inDays;
          if (lastDay != -100) {
            daysBetween = dayOfYear - lastDay;
          }
          lastDay = dayOfYear;
        }
      }
      final recommended = RecoveryCalculator.getRecommendedInterval(muscle);
      if (daysBetween < recommended - 1) {
        recoveryScore -= 8; // Too frequent
      }
    }
    score += recoveryScore.clamp(0, 25);

    // 4. 分化均衡度 (25分)
    int balanceScore = 0;
    final muscleCount = frequency.length;
    if (muscleCount >= 4) balanceScore = 25;
    else if (muscleCount >= 3) balanceScore = 15;
    else if (muscleCount >= 2) balanceScore = 10;
    score += balanceScore;

    return score.clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: AppTheme.accent,
          backgroundColor: isDark ? AppTheme.cardDark : AppTheme.cardLight,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Analysis',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),

                // Structure Score Card
                StructureScoreCard(totalScore: _totalScore),

                // Muscle Frequency Chart
                const MuscleFrequencyChart(),

                // Muscle Heatmap
                const MuscleHeatmap(),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
