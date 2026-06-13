import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../../../core/domain/enums.dart';
import '../../domain/models/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../models/exercise_entity.dart';
import '../sources/exercise_seed_loader.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  @override
  Future<List<Exercise>> getAllExercises() async {
    try {
      await ExerciseSeedLoader.loadIfNeeded();
      final isar = await IsarDatabase.instance;
      final entities = await isar.exerciseEntitys.where().findAll();
      return entities.map(_mapToDomain).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<Exercise?> getExerciseById(String id) async {
    try {
      await ExerciseSeedLoader.loadIfNeeded();
      final isar = await IsarDatabase.instance;
      final entity = await isar.exerciseEntitys.where().exerciseIdEqualTo(id).findFirst();
      return entity != null ? _mapToDomain(entity) : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category) async {
    await ExerciseSeedLoader.loadIfNeeded();
    final isar = await IsarDatabase.instance;
    final entities = await isar.exerciseEntitys.filter().categoryEqualTo(category.name).findAll();
    return entities.map(_mapToDomain).toList();
  }

  @override
  Future<void> seedExercisesIfNeeded() => ExerciseSeedLoader.loadIfNeeded();

  Exercise _mapToDomain(ExerciseEntity e) {
    return Exercise(
      id: e.exerciseId,
      name: e.name,
      description: e.description,
      instructions: e.instructions,
      category: ExerciseCategory.values.byName(e.category.toLowerCase()),
      movementPattern: MovementPattern.values.byName(e.movementPattern.toLowerCase()),
      isCompound: e.isCompound,
      priority: e.priority,
      primaryMuscles: e.primaryMuscles.map((m) => MuscleGroup.values.byName(m.toLowerCase())).toList(),
      secondaryMuscles: e.secondaryMuscles.map((m) => MuscleGroup.values.byName(m.toLowerCase())).toList(),
      equipment: EquipmentType.values.byName(e.equipment.toLowerCase()),
      difficulty: DifficultyLevel.values.byName(e.difficulty.toLowerCase()),
      contraindications: e.contraindications.map((c) => BodyPart.values.byName(c.toLowerCase())).toList(),
      replacementExercises: e.replacementExercises,
      caloriePerMinute: e.caloriePerMinute,
      images: ExerciseImages(
        startPositionUrl: e.imageStart,
        midPositionUrl: e.imageMiddle,
        endPositionUrl: e.imageEnd,
      ),
    );
  }
}
