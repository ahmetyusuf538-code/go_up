import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../../core/data/isar_database.dart';
import '../models/exercise_entity.dart';

class ExerciseSeedLoader {
  static Future<void> loadIfNeeded() async {
    try {
      final isar = await IsarDatabase.instance;
      final count = await isar.exerciseEntitys.count();
      if (count > 0) return;

      final jsonString = await rootBundle.loadString('assets/exercises.json');
      final jsonList = jsonDecode(jsonString) as List<dynamic>;

      final entities = jsonList.map((json) {
        return ExerciseEntity()
          ..exerciseId = json['id'] as String
          ..name = json['name'] as String
          ..description = json['description'] as String
          ..instructions = (json['instructions'] as List<dynamic>).cast<String>()
          ..category = json['category'] as String
          ..movementPattern = json['movementPattern'] as String
          ..isCompound = json['isCompound'] as bool
          ..priority = json['priority'] as int
          ..primaryMuscles = (json['primaryMuscles'] as List<dynamic>).cast<String>()
          ..secondaryMuscles = (json['secondaryMuscles'] as List<dynamic>).cast<String>()
          ..equipment = json['equipment'] as String
          ..difficulty = json['difficulty'] as String
          ..contraindications = (json['contraindications'] as List<dynamic>).cast<String>()
          ..replacementExercises = (json['replacementExercises'] as List<dynamic>).cast<String>()
          ..imageStart = json['images']['startPositionUrl'] as String
          ..imageMiddle = json['images']['midPositionUrl'] as String
          ..imageEnd = json['images']['endPositionUrl'] as String
          ..caloriePerMinute = (json['caloriePerMinute'] as num?)?.toDouble() ?? 4.0;
      }).toList();

      await isar.writeTxn(() async {
        await isar.exerciseEntitys.putAll(entities);
      });
    } catch (e) {
      // Silently handle - exercises may already be loaded or DB unavailable
    }
  }
}
