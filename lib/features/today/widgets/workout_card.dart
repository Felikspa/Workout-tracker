import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/models/workout.dart';
import '../../settings/translations.dart';

class WorkoutCard extends StatefulWidget {
  final Exercise exercise;
  final Function(Exercise) onUpdate;

  const WorkoutCard({
    super.key,
    required this.exercise,
    required this.onUpdate,
  });

  @override
  State<WorkoutCard> createState() => _WorkoutCardState();
}

class _WorkoutCardState extends State<WorkoutCard> {
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  late TextEditingController _rpeController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _repsController = TextEditingController();
    _rpeController = TextEditingController(text: '8');
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _rpeController.dispose();
    super.dispose();
  }

  void _addSet() {
    final weight = double.tryParse(_weightController.text) ?? 0;
    final reps = int.tryParse(_repsController.text) ?? 0;
    final rpe = double.tryParse(_rpeController.text) ?? 8;

    if (weight > 0 && reps > 0) {
      final newSet = ExerciseSet(
        weight: weight,
        reps: reps,
        rpe: rpe,
      );

      setState(() {
        final updatedExercise = widget.exercise.copyWith(
          sets: [...widget.exercise.sets, newSet],
        );
        widget.onUpdate(updatedExercise);
        _weightController.clear();
        _repsController.clear();
      });
    }
  }

  void _removeSet(int index) {
    setState(() {
      final sets = List<ExerciseSet>.from(widget.exercise.sets);
      sets.removeAt(index);
      final updatedExercise = widget.exercise.copyWith(sets: sets);
      widget.onUpdate(updatedExercise);
    });
  }

  void _showEditExerciseNameDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = TextEditingController(text: widget.exercise.name);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        title: Text(
          'Exercise Name',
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
            hintText: 'Enter exercise name',
            hintStyle: TextStyle(
              color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final updatedExercise = widget.exercise.copyWith(
                name: controller.text,
              );
              widget.onUpdate(updatedExercise);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _showEditExerciseNameDialog,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.exercise.name,
                          style: TextStyle(
                            color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.edit,
                        size: 14,
                        color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.getMuscleColor(widget.exercise.muscleGroup).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isEnglish ? widget.exercise.muscleGroup.english : widget.exercise.muscleGroup.chinese,
                  style: TextStyle(
                    color: AppTheme.getMuscleColor(widget.exercise.muscleGroup),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Sets Table Header
          if (widget.exercise.sets.isNotEmpty) ...[
            Row(
              children: [
                Expanded(flex: 2, child: Text(AppTranslations.translate(context, 'weight'), style: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight, fontSize: 12))),
                Expanded(flex: 2, child: Text(AppTranslations.translate(context, 'reps'), style: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight, fontSize: 12))),
                Expanded(flex: 2, child: Text(AppTranslations.translate(context, 'rpe'), style: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight, fontSize: 12))),
                const SizedBox(width: 40),
              ],
            ),
            const SizedBox(height: 8),
            ...widget.exercise.sets.asMap().entries.map((entry) {
              final index = entry.key;
              final set = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text('${set.weight} kg', style: TextStyle(color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight))),
                    Expanded(flex: 2, child: Text('${set.reps}', style: TextStyle(color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight))),
                    Expanded(flex: 2, child: Text('${set.rpe}', style: TextStyle(color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight))),
                    SizedBox(
                      width: 40,
                      child: IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight,
                        onPressed: () => _removeSet(index),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            Divider(color: isDark ? AppTheme.surfaceDark : AppTheme.secondaryLight),
          ],
          
          const SizedBox(height: 8),
          
          // Quick Add Set
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight),
                  decoration: InputDecoration(
                    hintText: 'kg',
                    hintStyle: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _repsController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight),
                  decoration: InputDecoration(
                    hintText: AppTranslations.translate(context, 'reps'),
                    hintStyle: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _rpeController,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: isDark ? AppTheme.textPrimary : AppTheme.textPrimaryLight),
                  decoration: InputDecoration(
                    hintText: AppTranslations.translate(context, 'rpe'),
                    hintStyle: TextStyle(color: isDark ? AppTheme.textTertiary : AppTheme.textTertiaryLight),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _addSet,
                icon: const Icon(Icons.add_circle),
                color: AppTheme.accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
