import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/enums/muscle_enum.dart';
import '../../../core/constants/muscle_groups.dart';
import '../../../data/models/training_plan.dart';
import '../../../data/database/database_helper.dart';
import 'widgets/plan_selector.dart';
import 'widgets/rhythm_alert_card.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  String _selectedPlan = 'PPL';
  List<Map<String, dynamic>> _rhythmAlerts = [];

  @override
  void initState() {
    super.initState();
    _loadPlan();
    _checkRhythmAlerts();
  }

  Future<void> _loadPlan() async {
    final planName = await _db.getSetting('selected_plan');
    if (planName != null) {
      setState(() {
        _selectedPlan = planName;
      });
    }
  }

  Future<void> _savePlan(String planName) async {
    await _db.setSetting('selected_plan', planName);
    setState(() {
      _selectedPlan = planName;
    });
  }

  Future<void> _checkRhythmAlerts() async {
    final workouts = await _db.getWorkouts(
      startDate: DateTime.now().subtract(const Duration(days: 30)),
    );

    final alerts = <Map<String, dynamic>>[];

    // Check for muscles not trained recently
    final muscleLastTrained = <MuscleGroup, DateTime?>{};

    for (final muscle in [MuscleGroup.chest, MuscleGroup.back, MuscleGroup.legs, MuscleGroup.shoulders, MuscleGroup.arms]) {
      for (final workout in workouts.reversed) {
        if (workout.muscleGroups.contains(muscle)) {
          muscleLastTrained[muscle] = workout.date;
          break;
        }
      }
      if (muscleLastTrained[muscle] == null) {
        muscleLastTrained[muscle] = null;
      }
    }

    for (final entry in muscleLastTrained.entries) {
      if (entry.value == null) {
        // Never trained
        continue;
      }
      final daysSince = DateTime.now().difference(entry.value!).inDays;
      if (daysSince >= 9) {
        alerts.add({
          'muscle': entry.key,
          'days': daysSince,
          'message': 'No ${entry.key.english.toLowerCase()} training for $daysSince days',
        });
      }
    }

    setState(() {
      _rhythmAlerts = alerts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _checkRhythmAlerts,
          color: AppTheme.accent,
          backgroundColor: AppTheme.cardDark,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'My Plan',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),

                // Rhythm Alerts
                if (_rhythmAlerts.isNotEmpty) ...[
                  ..._rhythmAlerts.map((alert) => RhythmAlertCard(
                    muscle: alert['muscle'] as MuscleGroup,
                    days: alert['days'] as int,
                  )),
                  const SizedBox(height: 8),
                ],

                // Plan Selector
                PlanSelector(
                  selectedPlan: _selectedPlan,
                  onPlanSelected: _savePlan,
                ),

                const SizedBox(height: 24),

                // Plan Details
                _buildPlanDetails(),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanDetails() {
    final schedule = WorkoutTemplates.getSchedule(_selectedPlan);
    if (schedule == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$_selectedPlan Schedule',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...schedule.entries.map((entry) {
            final dayOfWeek = entry.key;
            final muscles = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      _getDayName(dayOfWeek),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      children: muscles.map((muscle) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.getMuscleColor(muscle).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            muscle == MuscleGroup.rest ? 'Rest' : muscle.english,
                            style: TextStyle(
                              color: AppTheme.getMuscleColor(muscle),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _getDayName(int dayOfWeek) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[dayOfWeek - 1];
  }
}
