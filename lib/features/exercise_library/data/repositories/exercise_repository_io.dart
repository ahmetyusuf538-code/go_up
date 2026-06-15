import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../../core/data/json_store.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';

String _camel(String snake) {
  final parts = snake.toLowerCase().split('_');
  if (parts.isEmpty) return snake;
  return parts[0] + parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

class ExerciseRepositoryImpl implements ExerciseRepository {
  static const _collection = 'exercises';
  List<Exercise>? _cached;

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
    if (_cached != null) return _cached!;
    await _seedIfNeeded();
    final items = await JsonStore.getAll(_collection);
    if (items.isNotEmpty) {
      _cached = items.map(_fromJson).toList();
      return _cached!;
    }
    // Fallback: load directly from assets
    final jsonString = await rootBundle.loadString('assets/exercises.json');
    final jsonList = jsonDecode(jsonString) as List<dynamic>;
    _cached = jsonList.map((e) => _fromJson(e as Map<String, dynamic>)).toList();
    return _cached!;
  }

  @override
  Future<Exercise?> getExerciseById(String id) async {
    await _seedIfNeeded();
    final json = await JsonStore.get(_collection, id);
    if (json != null) return _fromJson(json);
    // Fallback: search in asset
    final all = await getAllExercises();
    return all.cast<Exercise?>().firstWhere((e) => e!.id == id, orElse: () => null);
  }

  @override
  Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category) async {
    await _seedIfNeeded();
    final items = await JsonStore.getAll(_collection);
    final target = category.name
        .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m.group(0)}')
        .toUpperCase();
    return items
        .where((e) => e['category'] == target)
        .map(_fromJson)
        .toList();
  }

  @override
  Future<void> seedExercisesIfNeeded() => _seedIfNeeded();

  Exercise _fromJson(Map<String, dynamic> j) => Exercise(
    id: j['id'] as String,
    name: j['name'] as String,
    description: j['description'] as String,
    instructions: (j['instructions'] as List<dynamic>).cast<String>(),
    category: ExerciseCategory.values.byName(_camel(j['category'] as String)),
    movementPattern: MovementPattern.values.byName(_camel(j['movementPattern'] as String)),
    isCompound: (j['isCompound'] as bool?) ?? false,
    priority: (j['priority'] as int?) ?? 3,
    primaryMuscles: (j['primaryMuscles'] as List<dynamic>).map((m) => MuscleGroup.values.byName(_camel(m as String))).toList(),
    secondaryMuscles: (j['secondaryMuscles'] as List<dynamic>).map((m) => MuscleGroup.values.byName(_camel(m as String))).toList(),
    equipment: EquipmentType.values.byName(_camel(j['equipment'] as String)),
    difficulty: DifficultyLevel.values.byName(_camel(j['difficulty'] as String)),
    contraindications: (j['contraindications'] as List<dynamic>).map((c) => BodyPart.values.byName(_camel(c as String))).toList(),
    replacementExercises: (j['replacementExercises'] as List<dynamic>).cast<String>(),
    caloriePerMinute: (j['caloriePerMinute'] as num?)?.toDouble() ?? 4.0,
    images: ExerciseImages(
      startPositionUrl: j['images']['startPositionUrl'] as String,
      midPositionUrl: j['images']['midPositionUrl'] as String,
      endPositionUrl: j['images']['endPositionUrl'] as String,
    ),
  );
}
