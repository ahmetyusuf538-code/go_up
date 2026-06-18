import 'dart:convert';
import 'package:flutter/foundation.dart';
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

/// Safe enum lookup that skips unknown values instead of crashing
List<T> _enumList<T extends Enum>(List<dynamic> values, String Function(String) convert, List<T> all) {
  return values
      .map((v) => convert(v as String))
      .where((name) => all.any((e) => e.name == name))
      .map((name) => all.firstWhere((e) => e.name == name))
      .toList();
}

T _enumValue<T extends Enum>(String value, String Function(String) convert, List<T> all) {
  final name = convert(value);
  return all.firstWhere((e) => e.name == name);
}

class ExerciseRepositoryImpl implements ExerciseRepository {
  static const _collection = 'exercises';
  List<Exercise>? _cached;

  Future<void> _seedIfNeeded() async {
    try {
      final count = await JsonStore.count(_collection);
      if (count > 0) return;

      final jsonString = await rootBundle.loadString('assets/exercises.json');
      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      final items = jsonList.cast<Map<String, dynamic>>();
      await JsonStore.putAll(_collection, items, (e) => e['id'] as String);
    } catch (e, stack) {
      debugPrint('SEED ERROR: $e');
      debugPrint('$stack');
    }
  }

  @override
  Future<List<Exercise>> getAllExercises() async {
    if (_cached != null) return _cached!;
    await _seedIfNeeded();
    final items = await JsonStore.getAll(_collection);
    if (items.isNotEmpty) {
      final exercises = <Exercise>[];
      for (final item in items) {
        try {
          exercises.add(_fromJson(item));
        } catch (e) {
          debugPrint('Skipping exercise ${item['id']}: $e');
        }
      }
      _cached = exercises;
      return _cached!;
    }
    final jsonString = await rootBundle.loadString('assets/exercises.json');
    final jsonList = jsonDecode(jsonString) as List<dynamic>;
    final exercises = <Exercise>[];
    for (final item in jsonList) {
      try {
        exercises.add(_fromJson(item as Map<String, dynamic>));
      } catch (e) {
        debugPrint('Skipping fallback exercise: $e');
      }
    }
    _cached = exercises;
    return _cached!;
  }

  @override
  Future<Exercise?> getExerciseById(String id) async {
    if (_cached != null) {
      return _cached!.cast<Exercise?>().firstWhere((e) => e!.id == id, orElse: () => null);
    }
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

  Exercise _fromJson(Map<String, dynamic> j) {
    return Exercise(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String,
        instructions: (j['instructions'] as List<dynamic>).cast<String>(),
        category: _enumValue(j['category'] as String, _camel, ExerciseCategory.values),
        movementPattern: _enumValue(j['movementPattern'] as String, _camel, MovementPattern.values),
        isCompound: (j['isCompound'] as bool?) ?? false,
        priority: (j['priority'] as int?) ?? 3,
        primaryMuscles: _enumList(j['primaryMuscles'] as List<dynamic>, _camel, MuscleGroup.values),
        secondaryMuscles: _enumList(j['secondaryMuscles'] as List<dynamic>, _camel, MuscleGroup.values),
        equipment: _enumValue(j['equipment'] as String, _camel, EquipmentType.values),
        difficulty: _enumValue(j['difficulty'] as String, _camel, DifficultyLevel.values),
        contraindications: _enumList(j['contraindications'] as List<dynamic>, _camel, BodyPart.values),
        replacementExercises: (j['replacementExercises'] as List<dynamic>).cast<String>(),
        caloriePerMinute: (j['caloriePerMinute'] as num?)?.toDouble() ?? 4.0,
        images: ExerciseImages(
          startPositionUrl: j['images']['startPositionUrl'] as String,
          midPositionUrl: j['images']['midPositionUrl'] as String,
          endPositionUrl: j['images']['endPositionUrl'] as String,
        ),
      );
  }
}
