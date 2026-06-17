import '../../../../../core/data/json_store.dart';
import '../../domain/services/coaching/models/recommendation_cooldown.dart';
import '../../domain/services/coaching/models/recommendation_type.dart';
import '../../domain/services/coaching/program_memory.dart';

class ProgramMemoryRepository {
  static const _collection = 'program_memory';
  static const _id = '1';

  Future<ProgramMemory> getMemory() async {
    final json = await JsonStore.get(_collection, _id);
    if (json == null) return const ProgramMemory();
    return ProgramMemory.fromJson(json);
  }

  Future<void> recordCompletion() async {
    final json = await JsonStore.get(_collection, _id);
    final memory = json != null
        ? ProgramMemory.fromJson(json)
        : const ProgramMemory();
    final updated = memory.withCompletion(DateTime.now());
    await JsonStore.put(_collection, _id, updated.toJson());
  }

  Future<void> saveReplacementPreference(
      String exerciseId, String replacementId) async {
    final memory = await getMemory();
    final updated = memory.withReplacement(exerciseId, replacementId);
    await JsonStore.put(_collection, _id, updated.toJson());
  }

  Future<void> dismissReplacement(String exerciseId) async {
    final memory = await getMemory();
    final updated = memory.withDismissedReplacement(exerciseId);
    await JsonStore.put(_collection, _id, updated.toJson());
  }

  Future<void> saveCooldown(String type, String? targetId, DateTime expiresAt) async {
    final memory = await getMemory();
    final cooldown = RecommendationCooldown(
      type: RecommendationType.values.byName(type),
      targetId: targetId,
      expiresAt: expiresAt,
    );
    final updated = memory.withCooldown(cooldown);
    await JsonStore.put(_collection, _id, updated.toJson());
  }

  Future<void> clearReplacements() async {
    final memory = await getMemory();
    final updated = memory.clearReplacements();
    await JsonStore.put(_collection, _id, updated.toJson());
  }
}
