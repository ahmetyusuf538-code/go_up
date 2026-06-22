import 'models/recommendation_cooldown.dart';

class ProgramMemory {
  final DateTime? lastCompletedAt;
  final Map<String, String> replacementPreferences;
  final List<String> dismissedReplacementExerciseIds;
  final List<RecommendationCooldown> cooldowns;

  const ProgramMemory({
    this.lastCompletedAt,
    this.replacementPreferences = const {},
    this.dismissedReplacementExerciseIds = const [],
    this.cooldowns = const [],
  });

  ProgramMemory withCompletion(DateTime completedAt) => ProgramMemory(
        lastCompletedAt: completedAt,
        replacementPreferences: replacementPreferences,
        dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
        cooldowns: cooldowns,
      );

  ProgramMemory withReplacement(String exerciseId, String replacementId) {
    final prefs = Map<String, String>.from(replacementPreferences);
    prefs[exerciseId] = replacementId;
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: prefs,
      dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
      cooldowns: cooldowns,
    );
  }

  ProgramMemory withDismissedReplacement(String exerciseId) {
    final dismissed =
        List<String>.from(dismissedReplacementExerciseIds);
    if (!dismissed.contains(exerciseId)) dismissed.add(exerciseId);
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: replacementPreferences,
      dismissedReplacementExerciseIds: dismissed,
      cooldowns: cooldowns,
    );
  }

  ProgramMemory clearReplacements() => ProgramMemory(
        lastCompletedAt: lastCompletedAt,
        replacementPreferences: const {},
        dismissedReplacementExerciseIds: const [],
        cooldowns: cooldowns,
      );

  ProgramMemory withCooldown(RecommendationCooldown c) {
    final updated = cooldowns
        .where((existing) => !existing.matches(c.type, c.targetId))
        .toList();
    updated.add(c);
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: replacementPreferences,
      dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
      cooldowns: updated,
    );
  }

  Map<String, dynamic> toJson() => {
        'lastCompletedAt': lastCompletedAt?.toIso8601String(),
        'replacementPreferences': replacementPreferences,
        'dismissedReplacementExerciseIds': dismissedReplacementExerciseIds,
        'cooldowns': cooldowns.map((c) => c.toJson()).toList(),
      };

  factory ProgramMemory.fromJson(Map<String, dynamic> json) {
    final dismissed = List<String>.from(
        json['dismissedReplacementExerciseIds'] as List? ??
            json['dismissedReplacementIds'] as List? ??
            []);
    final cooldowns = (json['cooldowns'] as List?)
            ?.map((c) =>
                RecommendationCooldown.fromJson(c as Map<String, dynamic>))
            .toList() ??
        const [];
    return ProgramMemory(
      lastCompletedAt: json['lastCompletedAt'] != null
          ? DateTime.parse(json['lastCompletedAt'] as String)
          : null,
      replacementPreferences: Map<String, String>.from(
          json['replacementPreferences'] as Map? ?? {}),
      dismissedReplacementExerciseIds: dismissed,
      cooldowns: cooldowns,
    );
  }
}
