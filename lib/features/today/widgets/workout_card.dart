import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/models/workout.dart';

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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.exercise.name,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.getMuscleColor(widget.exercise.muscleGroup).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.exercise.muscleGroup.english,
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
            const Row(
              children: [
                Expanded(flex: 2, child: Text('Weight', style: TextStyle(color: AppTheme.textTertiary, fontSize: 12))),
                Expanded(flex: 2, child: Text('Reps', style: TextStyle(color: AppTheme.textTertiary, fontSize: 12))),
                Expanded(flex: 2, child: Text('RPE', style: TextStyle(color: AppTheme.textTertiary, fontSize: 12))),
                SizedBox(width: 40),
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
                    Expanded(flex: 2, child: Text('${set.weight} kg', style: const TextStyle(color: AppTheme.textPrimary))),
                    Expanded(flex: 2, child: Text('${set.reps}', style: const TextStyle(color: AppTheme.textPrimary))),
                    Expanded(flex: 2, child: Text('${set.rpe}', style: const TextStyle(color: AppTheme.textPrimary))),
                    SizedBox(
                      width: 40,
                      child: IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        color: AppTheme.textTertiary,
                        onPressed: () => _removeSet(index),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            const Divider(color: AppTheme.surfaceDark),
          ],
          
          const SizedBox(height: 8),
          
          // Quick Add Set
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'kg',
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _repsController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Reps',
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _rpeController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'RPE',
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
