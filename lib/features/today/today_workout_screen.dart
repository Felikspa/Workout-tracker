import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_theme.dart';
import '../../core/enums/muscle_enum.dart';
import '../../core/constants/muscle_groups.dart';
import '../../data/models/workout.dart';
import '../../data/database/database_helper.dart';
import '../settings/settings_provider.dart';
import '../settings/translations.dart';
import 'widgets/workout_card.dart';
import 'widgets/auto_intensity_badge.dart';

class TodayWorkoutScreen extends StatefulWidget {
  const TodayWorkoutScreen({super.key});

  @override
  State<TodayWorkoutScreen> createState() => _TodayWorkoutScreenState();
}

class _TodayWorkoutScreenState extends State<TodayWorkoutScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  Workout? _todayWorkout;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _loadTodayWorkout();
  }

  Future<void> _loadTodayWorkout() async {
    final workout = await _db.getWorkoutByDate(DateTime.now());
    setState(() {
      _todayWorkout = workout;
    });
  }

  void _startNewWorkout() {
    setState(() {
      _isRecording = true;
      _todayWorkout = Workout(
        date: DateTime.now(),
        muscleGroups: [],
        exercises: [],
      );
    });
  }

  void _saveWorkout() async {
    if (_todayWorkout != null) {
      await _db.insertWorkout(_todayWorkout!);
      setState(() {
        _isRecording = false;
      });
      _loadTodayWorkout();
    }
  }

  void _cancelWorkout() {
    setState(() {
      _isRecording = false;
      _todayWorkout = null;
    });
  }

  void _addExercise(MuscleGroup muscle) {
    final exercise = Exercise(
      name: ExerciseDatabase.getExercisesForMuscle(muscle).first,
      muscleGroup: muscle,
      sets: [],
    );
    
    setState(() {
      _todayWorkout = _todayWorkout!.copyWith(
        muscleGroups: [..._todayWorkout!.muscleGroups, muscle],
        exercises: [..._todayWorkout!.exercises, exercise],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = Provider.of<SettingsProvider>(context);
    
    return Scaffold(
      backgroundColor: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => _showEditWorkoutNameDialog(context, settings),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _todayWorkout?.name ?? AppTranslations.translate(context, 'todays_training'),
                                  style: Theme.of(context).textTheme.headlineLarge,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.edit,
                                size: 18,
                                color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getTodayMuscleText(),
                          style: TextStyle(
                            color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!_isRecording && _todayWorkout == null)
                    ElevatedButton(
                      onPressed: _startNewWorkout,
                      child: Text(AppTranslations.translate(context, 'start')),
                    ),
                ],
              ),
            ),

            // Auto Intensity Badge
            if (_todayWorkout != null && _todayWorkout!.exercises.isNotEmpty)
              AutoIntensityBadge(workout: _todayWorkout!),

            // Workout Content
            Expanded(
              child: _isRecording || _todayWorkout != null
                  ? _buildWorkoutContent()
                  : _buildEmptyState(),
            ),

            // Action Buttons
            if (_isRecording)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _cancelWorkout,
                        child: Text(
                          AppTranslations.translate(context, 'cancel'),
                          style: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveWorkout,
                        child: Text(AppTranslations.translate(context, 'save')),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showEditWorkoutNameDialog(BuildContext context, SettingsProvider settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = TextEditingController(text: _todayWorkout?.name ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        title: Text(
          AppTranslations.translate(context, 'workout_name'),
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
          ),
          decoration: InputDecoration(
            hintText: AppTranslations.translate(context, 'enter_workout_name'),
            hintStyle: TextStyle(
              color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppTranslations.translate(context, 'cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _todayWorkout = _todayWorkout?.copyWith(
                  name: controller.text.isEmpty ? null : controller.text,
                );
              });
              Navigator.pop(context);
            },
            child: Text(AppTranslations.translate(context, 'save')),
          ),
        ],
      ),
    );
  }

  String _getTodayMuscleText() {
    if (_todayWorkout != null && _todayWorkout!.muscleGroups.isNotEmpty) {
      // Get language from context
      final isEnglish = Localizations.localeOf(context).languageCode == 'en';
      return _todayWorkout!.muscleGroups.map((m) => isEnglish ? m.english : m.chinese).join(' + ');
    }
    return AppTranslations.translate(context, 'ready_to_train');
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center_outlined,
            size: 64,
            color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
          ),
          const SizedBox(height: 16),
          Text(
            AppTranslations.translate(context, 'no_workout_scheduled'),
            style: TextStyle(
              color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppTranslations.translate(context, 'tap_start_to_begin'),
            style: TextStyle(
              color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutContent() {
    if (_todayWorkout!.exercises.isEmpty) {
      return _buildMuscleSelector();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _todayWorkout!.exercises.length + 1,
      itemBuilder: (context, index) {
        if (index == _todayWorkout!.exercises.length) {
          return _buildAddExerciseButton();
        }
        return WorkoutCard(
          exercise: _todayWorkout!.exercises[index],
          onUpdate: (updated) {
            setState(() {
              final exercises = List<Exercise>.from(_todayWorkout!.exercises);
              exercises[index] = updated;
              _todayWorkout = _todayWorkout!.copyWith(exercises: exercises);
            });
          },
        );
      },
    );
  }

  Widget _buildMuscleSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.translate(context, 'select_muscle_groups'),
            style: TextStyle(
              color: isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              MuscleGroup.chest,
              MuscleGroup.back,
              MuscleGroup.legs,
              MuscleGroup.shoulders,
              MuscleGroup.arms,
            ].map((muscle) {
              return GestureDetector(
                onTap: () => _addExercise(muscle),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.getMuscleColor(muscle).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppTheme.getMuscleColor(muscle),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    isEnglish ? muscle.english : muscle.chinese,
                    style: TextStyle(
                      color: AppTheme.getMuscleColor(muscle),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddExerciseButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: TextButton.icon(
          onPressed: () {
            if (_todayWorkout!.muscleGroups.isNotEmpty) {
              _addExercise(_todayWorkout!.muscleGroups.first);
            }
          },
          icon: const Icon(Icons.add),
          label: Text(AppTranslations.translate(context, 'add_exercise')),
        ),
      ),
    );
  }
}
