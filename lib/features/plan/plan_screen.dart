import 'package:flutter/material.dart';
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
  List<TrainingPlan> _customPlans = [];

  @override
  void initState() {
    super.initState();
    _loadPlan();
    _checkRhythmAlerts();
    _loadCustomPlans();
  }

  Future<void> _loadPlan() async {
    final planName = await _db.getSetting('selected_plan');
    if (planName != null) {
      setState(() {
        _selectedPlan = planName;
      });
    }
  }

  Future<void> _loadCustomPlans() async {
    final plans = await _db.getPlans();
    setState(() {
      _customPlans = plans.where((p) => p.isCustom).toList();
    });
  }

  Future<void> _savePlan(String planName) async {
    await _db.setSetting('selected_plan', planName);
    setState(() {
      _selectedPlan = planName;
    });
  }

  void _showAddCustomPlanDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        title: Text(
          'Create Custom Plan',
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              style: TextStyle(
                color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
              ),
              decoration: InputDecoration(
                hintText: 'Plan name',
                hintStyle: TextStyle(
                  color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'You can customize the schedule after creating the plan.',
              style: TextStyle(
                color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final newPlan = TrainingPlan(
                  name: controller.text,
                  schedule: {
                    1: [MuscleGroup.rest],
                    2: [MuscleGroup.rest],
                    3: [MuscleGroup.rest],
                    4: [MuscleGroup.rest],
                    5: [MuscleGroup.rest],
                    6: [MuscleGroup.rest],
                    7: [MuscleGroup.rest],
                  },
                  isCustom: true,
                );
                await _db.insertPlan(newPlan);
                await _loadCustomPlans();
                if (mounted) {
                  Navigator.pop(context);
                  _savePlan(newPlan.name);
                  _showEditPlanDialog(newPlan);
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditPlanDialog(TrainingPlan? plan) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = plan != null;
    final schedule = isEditing 
        ? Map<int, List<MuscleGroup>>.from(plan.schedule)
        : <int, List<MuscleGroup>>{
            1: [MuscleGroup.rest],
            2: [MuscleGroup.rest],
            3: [MuscleGroup.rest],
            4: [MuscleGroup.rest],
            5: [MuscleGroup.rest],
            6: [MuscleGroup.rest],
            7: [MuscleGroup.rest],
          };
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? AppTheme.cardDark : AppTheme.cardLight,
            title: Text(
              isEditing ? 'Edit Plan: ${plan!.name}' : 'Create Custom Plan',
              style: TextStyle(
                color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...List.generate(7, (index) {
                      final dayOfWeek = index + 1;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 70,
                              child: Text(
                                _getDayName(dayOfWeek),
                                style: TextStyle(
                                  color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  MuscleGroup.chest,
                                  MuscleGroup.back,
                                  MuscleGroup.legs,
                                  MuscleGroup.shoulders,
                                  MuscleGroup.arms,
                                  MuscleGroup.rest,
                                ].map((muscle) {
                                  final isSelected = schedule[dayOfWeek]?.contains(muscle) ?? false;
                                  return GestureDetector(
                                    onTap: () {
                                      setDialogState(() {
                                        if (muscle == MuscleGroup.rest) {
                                          schedule[dayOfWeek] = [MuscleGroup.rest];
                                        } else {
                                          final current = schedule[dayOfWeek] ?? [];
                                          if (isSelected) {
                                            current.remove(muscle);
                                            if (current.isEmpty) {
                                              current.add(MuscleGroup.rest);
                                            }
                                            schedule[dayOfWeek] = current;
                                          } else {
                                            current.remove(MuscleGroup.rest);
                                            schedule[dayOfWeek] = [...current, muscle];
                                          }
                                        }
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isSelected 
                                            ? AppTheme.getMuscleColor(muscle).withOpacity(0.3)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected 
                                              ? AppTheme.getMuscleColor(muscle)
                                              : (isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        muscle == MuscleGroup.rest ? 'Rest' : muscle.english.substring(0, 3),
                                        style: TextStyle(
                                          color: isSelected 
                                              ? AppTheme.getMuscleColor(muscle)
                                              : (isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                                          fontSize: 10,
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                        ),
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
              ),
            ),
            actions: [
              if (isEditing)
                TextButton(
                  onPressed: () async {
                    // Delete the plan
                    await _db.deletePlan(plan.id);
                    await _loadCustomPlans();
                    if (mounted) {
                      Navigator.pop(context);
                      setState(() {
                        _selectedPlan = 'PPL';
                      });
                      _savePlan('PPL');
                    }
                  },
                  child: Text(
                    'Delete',
                    style: TextStyle(color: Colors.red[400]),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (isEditing) {
                    final updatedPlan = plan.copyWith(schedule: schedule);
                    await _db.insertPlan(updatedPlan);
                  } else {
                    // This branch is handled in _showAddCustomPlanDialog
                  }
                  await _loadCustomPlans();
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {});
                  }
                },
                child: Text(isEditing ? 'Save' : 'Create'),
              ),
            ],
          );
        },
      ),
    );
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCustomPlan = _customPlans.any((p) => p.name == _selectedPlan);
    
    return Scaffold(
      backgroundColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _checkRhythmAlerts,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Plan',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      if (isCustomPlan)
                        IconButton(
                          onPressed: () {
                            final plan = _customPlans.firstWhere((p) => p.name == _selectedPlan);
                            _showEditPlanDialog(plan);
                          },
                          icon: Icon(
                            Icons.edit,
                            color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                          ),
                        ),
                    ],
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
                  onAddCustomPlan: _showAddCustomPlanDialog,
                  customPlanNames: _customPlans.map((p) => p.name).toList(),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // First check if it's a custom plan
    final customPlan = _customPlans.where((p) => p.name == _selectedPlan).firstOrNull;
    if (customPlan != null) {
      return _buildPlanDetailsWidget(isDark, customPlan.schedule, customPlan.name);
    }
    
    // Otherwise use template
    final schedule = WorkoutTemplates.getSchedule(_selectedPlan);
    if (schedule == null) return const SizedBox.shrink();
    
    return _buildPlanDetailsWidget(isDark, schedule, _selectedPlan);
  }

  Widget _buildPlanDetailsWidget(bool isDark, Map<int, List<MuscleGroup>> schedule, String planName) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$planName Schedule',
            style: TextStyle(
              color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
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
                      style: TextStyle(
                        color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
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
