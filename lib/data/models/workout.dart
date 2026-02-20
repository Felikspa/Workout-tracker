import 'package:uuid/uuid.dart';
import '../../core/enums/muscle_enum.dart';

class ExerciseSet {
  final String id;
  final double weight;
  final int reps;
  final double rpe;
  final bool isWarmup;
  
  ExerciseSet({
    String? id,
    required this.weight,
    required this.reps,
    required this.rpe,
    this.isWarmup = false,
  }) : id = id ?? const Uuid().v4();
  
  // Calculate volume for this set
  double get volume => weight * reps;
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weight': weight,
      'reps': reps,
      'rpe': rpe,
      'isWarmup': isWarmup,
    };
  }
  
  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      id: map['id'] as String,
      weight: (map['weight'] as num).toDouble(),
      reps: map['reps'] as int,
      rpe: (map['reps'] as num).toDouble(),
      isWarmup: map['isWarmup'] as bool? ?? false,
    );
  }
  
  ExerciseSet copyWith({
    String? id,
    double? weight,
    int? reps,
    double? rpe,
    bool? isWarmup,
  }) {
    return ExerciseSet(
      id: id ?? this.id,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      rpe: rpe ?? this.rpe,
      isWarmup: isWarmup ?? this.isWarmup,
    );
  }
}

class Exercise {
  final String id;
  final String name;
  final MuscleGroup muscleGroup;
  final List<ExerciseSet> sets;
  
  Exercise({
    String? id,
    required this.name,
    required this.muscleGroup,
    List<ExerciseSet>? sets,
  }) : id = id ?? const Uuid().v4(), sets = sets ?? [];
  
  // Calculate total volume for this exercise
  double get totalVolume {
    return sets.where((s) => !s.isWarmup).fold(0.0, (sum, s) => sum + s.volume);
  }
  
  // Calculate average RPE (excluding warmup sets)
  double get averageRPE {
    final workingSets = sets.where((s) => !s.isWarmup).toList();
    if (workingSets.isEmpty) return 0;
    return workingSets.fold(0.0, (sum, s) => sum + s.rpe) / workingSets.length;
  }
  
  // Get total set count (excluding warmup)
  int get workingSetCount => sets.where((s) => !s.isWarmup).length;
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup.index,
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }
  
  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as String,
      name: map['name'] as String,
      muscleGroup: MuscleGroup.values[map['muscleGroup'] as int],
      sets: (map['sets'] as List?)?.map((s) => ExerciseSet.fromMap(s as Map<String, dynamic>)).toList() ?? [],
    );
  }
  
  Exercise copyWith({
    String? id,
    String? name,
    MuscleGroup? muscleGroup,
    List<ExerciseSet>? sets,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      sets: sets ?? this.sets,
    );
  }
}

class Workout {
  final String id;
  final DateTime date;
  final String? name; // 自定义训练名称
  final List<MuscleGroup> muscleGroups;
  final List<Exercise> exercises;
  final String? notes;
  final DateTime createdAt;
  
  Workout({
    String? id,
    required this.date,
    this.name,
    required this.muscleGroups,
    List<Exercise>? exercises,
    this.notes,
    DateTime? createdAt,
  }) : id = id ?? const Uuid().v4(), 
       exercises = exercises ?? [],
       createdAt = createdAt ?? DateTime.now();
  
  // Calculate total training volume
  double get totalVolume {
    return exercises.fold(0.0, (sum, e) => sum + e.totalVolume);
  }
  
  // Calculate average RPE across all exercises
  double get averageRPE {
    if (exercises.isEmpty) return 0;
    final totalRPE = exercises.fold(0.0, (sum, e) => sum + e.averageRPE);
    return totalRPE / exercises.length;
  }
  
  // Get total set count
  int get totalSets {
    return exercises.fold(0, (sum, e) => sum + e.workingSetCount);
  }
  
  // Check if this is a rest day
  bool get isRestDay => muscleGroups.isEmpty || muscleGroups.contains(MuscleGroup.rest);
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'name': name,
      'muscleGroups': muscleGroups.map((m) => m.index).toList(),
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  factory Workout.fromMap(Map<String, dynamic> map) {
    return Workout(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      name: map['name'] as String?,
      muscleGroups: (map['muscleGroups'] as List).map((m) => MuscleGroup.values[m as int]).toList(),
      exercises: (map['exercises'] as List?)?.map((e) => Exercise.fromMap(e as Map<String, dynamic>)).toList() ?? [],
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
  
  Workout copyWith({
    String? id,
    DateTime? date,
    String? name,
    List<MuscleGroup>? muscleGroups,
    List<Exercise>? exercises,
    String? notes,
    DateTime? createdAt,
  }) {
    return Workout(
      id: id ?? this.id,
      date: date ?? this.date,
      name: name ?? this.name,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      exercises: exercises ?? this.exercises,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
