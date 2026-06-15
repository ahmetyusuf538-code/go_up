import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../../core/data/json_store.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  static const _collection = 'exercises';

  Future<void> _seedIfNeeded() async {
    final count = await JsonStore.count(_collection);
    if (count > 0) return;

    final jsonString = await rootBundle.loadString('assets/exercises.json');
    final jsonList = jsonDecode(jsonString) as List<dynamic>;
    final items = jsonList.cast<Map<String, dynamic>>();
    await JsonStore.putAll(_collection, items, (e) => e['id'] as String);
  }

  @override
  Future<List<Exercise>> getAllExercises() async {
    await _seedIfNeeded();
    final items = await JsonStore.getAll(_collection);
    return items.map(_fromJson).toList();
  }

  @override
  Future<Exercise?> getExerciseById(String id) async {
    await _seedIfNeeded();
    final json = await JsonStore.get(_collection, id);
    return json != null ? _fromJson(json) : null;
  }

  @override
  Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category) async {
    await _seedIfNeeded();
    final items = await JsonStore.getAll(_collection);
    return items.where((e) => e['category'] == category.name.toUpperCase()).map(_fromJson).toList();
  }

  @override
  Future<void> seedExercisesIfNeeded() => _seedIfNeeded();

  Exercise _fromJson(Map<String, dynamic> j) => Exercise(
    id: j['id'] as String,
    name: j['name'] as String,
    description: j['description'] as String,
    instructions: (j['instructions'] as List<dynamic>).cast<String>(),
    category: ExerciseCategory.values.byName((j['category'] as String).toLowerCase()),
    movementPattern: MovementPattern.values.byName((j['movementPattern'] as String).toLowerCase()),
    isCompound: j['isCompound'] as bool,
    priority: j['priority'] as int,
    primaryMuscles: (j['primaryMuscles'] as List<dynamic>).map((m) => MuscleGroup.values.byName((m as String).toLowerCase())).toList(),
    secondaryMuscles: (j['secondaryMuscles'] as List<dynamic>).map((m) => MuscleGroup.values.byName((m as String).toLowerCase())).toList(),
    equipment: EquipmentType.values.byName((j['equipment'] as String).toLowerCase()),
    difficulty: DifficultyLevel.values.byName((j['difficulty'] as String).toLowerCase()),
    contraindications: (j['contraindications'] as List<dynamic>).map((c) => BodyPart.values.byName((c as String).toLowerCase())).toList(),
    replacementExercises: (j['replacementExercises'] as List<dynamic>).cast<String>(),
    caloriePerMinute: (j['caloriePerMinute'] as num?)?.toDouble() ?? 4.0,
    images: ExerciseImages(
      startPositionUrl: j['images']['startPositionUrl'] as String,
      midPositionUrl: j['images']['midPositionUrl'] as String,
      endPositionUrl: j['images']['endPositionUrl'] as String,
    ),
  );
}
