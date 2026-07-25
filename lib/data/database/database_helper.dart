import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../core/enums/muscle_enum.dart';
import '../models/workout.dart';
import '../models/training_plan.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  
  factory DatabaseHelper() => _instance;
  
  DatabaseHelper._internal();
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'muscleclock.db');
    
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add name column to workouts table
      await db.execute('ALTER TABLE workouts ADD COLUMN name TEXT');
    }
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // Workouts table
    await db.execute('''
      CREATE TABLE workouts (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        muscleGroups TEXT NOT NULL,
        exercises TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
    
    // Training plans table
    await db.execute('''
      CREATE TABLE training_plans (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        schedule TEXT NOT NULL,
        isCustom INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');
    
    // Settings table
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    
    // Create indexes
    await db.execute('CREATE INDEX idx_workouts_date ON workouts(date)');
  }
  
  // Workout CRUD operations
  Future<int> insertWorkout(Workout workout) async {
    final db = await database;
    return await db.insert(
      'workouts',
      {
        'id': workout.id,
        'date': workout.date.toIso8601String(),
        'name': workout.name,
        'muscleGroups': jsonEncode(workout.muscleGroups.map((m) => m.index).toList()),
        'exercises': jsonEncode(workout.exercises.map((e) => e.toMap()).toList()),
        'notes': workout.notes,
        'createdAt': workout.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<Workout>> getWorkouts({DateTime? startDate, DateTime? endDate}) async {
    final db = await database;
    
    String whereClause = '';
    List<dynamic> whereArgs = [];
    
    if (startDate != null && endDate != null) {
      whereClause = 'date BETWEEN ? AND ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    } else if (startDate != null) {
      whereClause = 'date >= ?';
      whereArgs = [startDate.toIso8601String()];
    } else if (endDate != null) {
      whereClause = 'date <= ?';
      whereArgs = [endDate.toIso8601String()];
    }
    
    final List<Map<String, dynamic>> maps = await db.query(
      'workouts',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'date DESC',
    );
    
    return maps.map((map) => _workoutFromDb(map)).toList();
  }
  
  Future<Workout?> getWorkoutByDate(DateTime date) async {
    final db = await database;
    final dateStr = DateTime(date.year, date.month, date.day).toIso8601String();
    
    final List<Map<String, dynamic>> maps = await db.query(
      'workouts',
      where: 'date LIKE ?',
      whereArgs: ['$dateStr%'],
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return _workoutFromDb(maps.first);
  }
  
  Future<int> updateWorkout(Workout workout) async {
    final db = await database;
    return await db.update(
      'workouts',
      {
        'name': workout.name,
        'muscleGroups': jsonEncode(workout.muscleGroups.map((m) => m.index).toList()),
        'exercises': jsonEncode(workout.exercises.map((e) => e.toMap()).toList()),
        'notes': workout.notes,
      },
      where: 'id = ?',
      whereArgs: [workout.id],
    );
  }
  
  Future<int> deleteWorkout(String id) async {
    final db = await database;
    return await db.delete(
      'workouts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  Workout _workoutFromDb(Map<String, dynamic> map) {
    final muscleGroups = (jsonDecode(map['muscleGroups'] as String) as List)
        .map((m) => m as int)
        .map((i) => i >= 0 && i < 6 ? i : 5)
        .map((i) => [0,1,2,3,4,5][i])
        .map((i) => _intToMuscleGroup(i))
        .toList();
    
    final exercisesList = jsonDecode(map['exercises'] as String) as List;
    
    return Workout(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      name: map['name'] as String?,
      muscleGroups: muscleGroups,
      exercises: exercisesList.map((e) => _exerciseFromJson(e as Map<String, dynamic>)).toList(),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
  
  MuscleGroup _intToMuscleGroup(int index) {
    if (index < 0 || index > 5) return MuscleGroup.rest;
    return MuscleGroup.values[index];
  }
  
  Exercise _exerciseFromJson(Map<String, dynamic> json) {
    final sets = (json['sets'] as List?)?.map((s) {
      return ExerciseSet(
        id: s['id'] as String,
        weight: (s['weight'] as num).toDouble(),
        reps: s['reps'] as int,
        rpe: (s['rpe'] as num).toDouble(),
        isWarmup: s['isWarmup'] as bool? ?? false,
      );
    }).toList() ?? [];
    
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: MuscleGroup.values[json['muscleGroup'] as int],
      sets: sets,
    );
  }
  
  // Training Plan operations
  Future<int> insertPlan(TrainingPlan plan) async {
    final db = await database;
    return await db.insert(
      'training_plans',
      {
        'id': plan.id,
        'name': plan.name,
        'schedule': jsonEncode(plan.schedule.map((key, value) => 
          MapEntry(key.toString(), value.map((m) => m.index).toList()))),
        'isCustom': plan.isCustom ? 1 : 0,
        'createdAt': plan.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<List<TrainingPlan>> getPlans() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('training_plans');
    
    return maps.map((map) {
      final scheduleMap = <int, List<MuscleGroup>>{};
      final rawSchedule = jsonDecode(map['schedule'] as String) as Map<String, dynamic>;
      rawSchedule.forEach((key, value) {
        scheduleMap[int.parse(key)] = (value as List)
            .map((m) => MuscleGroup.values[m as int])
            .toList();
      });
      
      return TrainingPlan(
        id: map['id'] as String,
        name: map['name'] as String,
        schedule: scheduleMap,
        isCustom: (map['isCustom'] as int) == 1,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
    }).toList();
  }
  
  Future<int> deletePlan(String id) async {
    final db = await database;
    return await db.delete(
      'training_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  // Settings operations
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<String?> getSetting(String key) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    
    if (maps.isEmpty) return null;
    return maps.first['value'] as String;
  }
  
  // Statistics
  Future<Map<MuscleGroup, int>> getMuscleGroupFrequency({int days = 30}) async {
    final db = await database;
    final startDate = DateTime.now().subtract(Duration(days: days));
    
    final List<Map<String, dynamic>> workouts = await db.query(
      'workouts',
      where: 'date >= ?',
      whereArgs: [startDate.toIso8601String()],
    );
    
    final frequency = <MuscleGroup, int>{};
    for (final workout in workouts) {
      final muscleGroups = (jsonDecode(workout['muscleGroups'] as String) as List)
          .map((m) => MuscleGroup.values[m as int])
          .toList();
      
      for (final muscle in muscleGroups) {
        if (muscle != MuscleGroup.rest) {
          frequency[muscle] = (frequency[muscle] ?? 0) + 1;
        }
      }
    }
    
    return frequency;
  }
}
