import '../../../../core/data/json_store.dart';
import '../../domain/models/exercise_adaptation.dart';
import '../../domain/repositories/adaptation_repository.dart';

class AdaptationRepositoryImpl implements AdaptationRepository {
  static const _collection = 'exercise_adaptations';

  @override
  Future<Map<String, ExerciseAdaptation>> getAllAdaptations() async {
    final all = await JsonStore.getAll(_collection);
    final result = <String, ExerciseAdaptation>{};
    for (final json in all) {
      final adaptation = ExerciseAdaptation.fromJson(json);
      result[adaptation.exerciseId] = adaptation;
    }
    return result;
  }

  @override
  Future<void> recordFeedback(String exerciseId, String difficulty) async {
    final json = await JsonStore.get(_collection, exerciseId);
    final adaptation = json != null
        ? ExerciseAdaptation.fromJson(json)
        : ExerciseAdaptation(exerciseId: exerciseId);

    final updated = adaptation.withAddedDifficulty(difficulty);
    await JsonStore.put(_collection, exerciseId, updated.toJson());
  }

  @override
  Future<void> recordUsage(String exerciseId, int programId) async {
    final json = await JsonStore.get(_collection, exerciseId);
    final adaptation = json != null
        ? ExerciseAdaptation.fromJson(json)
        : ExerciseAdaptation(exerciseId: exerciseId);

    final updated = adaptation.withUsage(programId);
    await JsonStore.put(_collection, exerciseId, updated.toJson());
  }
}
