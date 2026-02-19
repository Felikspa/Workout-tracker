import 'package:uuid/uuid.dart';
import '../../core/enums/muscle_enum.dart';

class TrainingPlan {
  final String id;
  final String name;
  final Map<int, List<MuscleGroup>> schedule;
  final bool isCustom;
  final DateTime createdAt;
  
  TrainingPlan({
    String? id,
    required this.name,
    required this.schedule,
    this.isCustom = false,
    DateTime? createdAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();
  
  // Get muscle groups for a specific day of week (1-7)
  List<MuscleGroup> getMusclesForDay(int dayOfWeek) {
    return schedule[dayOfWeek] ?? [MuscleGroup.rest];
  }
  
  // Get plan description
  String get description {
    final muscleCounts = <MuscleGroup, int>{};
    for (final muscles in schedule.values) {
      for (final muscle in muscles) {
        muscleCounts[muscle] = (muscleCounts[muscle] ?? 0) + 1;
      }
    }
    
    final parts = <String>[];
    muscleCounts.forEach((muscle, count) {
      if (muscle != MuscleGroup.rest) {
        parts.add('${muscle.english}: $count days');
      }
    });
    
    return parts.join(' | ');
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'schedule': schedule.map((key, value) => MapEntry(key.toString(), value.map((m) => m.index).toList())),
      'isCustom': isCustom,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  factory TrainingPlan.fromMap(Map<String, dynamic> map) {
    final scheduleMap = <int, List<MuscleGroup>>{};
    final rawSchedule = map['schedule'] as Map<String, dynamic>;
    rawSchedule.forEach((key, value) {
      scheduleMap[int.parse(key)] = (value as List).map((m) => MuscleGroup.values[m as int]).toList();
    });
    
    return TrainingPlan(
      id: map['id'] as String,
      name: map['name'] as String,
      schedule: scheduleMap,
      isCustom: map['isCustom'] as bool? ?? false,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
  
  TrainingPlan copyWith({
    String? id,
    String? name,
    Map<int, List<MuscleGroup>>? schedule,
    bool? isCustom,
    DateTime? createdAt,
  }) {
    return TrainingPlan(
      id: id ?? this.id,
      name: name ?? this.name,
      schedule: schedule ?? this.schedule,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
