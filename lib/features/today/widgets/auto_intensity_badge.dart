import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/models/workout.dart';
import '../../../data/database/database_helper.dart';

class AutoIntensityBadge extends StatefulWidget {
  final Workout workout;

  const AutoIntensityBadge({
    super.key,
    required this.workout,
  });

  @override
  State<AutoIntensityBadge> createState() => _AutoIntensityBadgeState();
}

class _AutoIntensityBadgeState extends State<AutoIntensityBadge> {
  final DatabaseHelper _db = DatabaseHelper();
  Workout? _previousWorkout;
  double _volumeChange = 0;
  String _recommendation = '';
  int _colorValue = 0;

  @override
  void initState() {
    super.initState();
    _loadPreviousWorkout();
  }

  Future<void> _loadPreviousWorkout() async {
    if (widget.workout.muscleGroups.isEmpty) return;

    final workouts = await _db.getWorkouts();
    
    // Find previous workout for the same muscle group
    Workout? previous;
    for (final w in workouts.reversed) {
      if (w.id != widget.workout.id && 
          w.muscleGroups.contains(widget.workout.muscleGroups.first)) {
        previous = w;
        break;
      }
    }

    if (previous != null && previous.totalVolume > 0) {
      final change = ((widget.workout.totalVolume - previous.totalVolume) / previous.totalVolume) * 100;
      
      setState(() {
        _previousWorkout = previous;
        _volumeChange = change;
        
        // Determine recommendation based on change
        if (change > 15) {
          _recommendation = 'High intensity! Consider 4+ days rest';
          _colorValue = 0xFFFF6B6B; // Red
        } else if (change > 0) {
          _recommendation = 'Progress (+${change.toStringAsFixed(0)}%). Keep it up!';
          _colorValue = 0xFF00D4AA; // Green/Accent
        } else if (change > -15) {
          _recommendation = 'Slight decrease. Recovery is normal.';
          _colorValue = 0xFF4ECDC4; // Blue
        } else {
          _recommendation = 'Significant drop. Check your recovery.';
          _colorValue = 0xFFFFEAA7; // Yellow
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_recommendation.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(_colorValue).withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(_colorValue).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _volumeChange > 0 ? Icons.trending_up : Icons.trending_down,
            color: Color(_colorValue),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_volumeChange != 0)
                  Text(
                    'Volume: ${_volumeChange > 0 ? '+' : ''}${_volumeChange.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: Color(_colorValue),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  _recommendation,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
