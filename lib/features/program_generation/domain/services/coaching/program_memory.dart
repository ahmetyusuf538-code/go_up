class ProgramMemory {
  final DateTime? lastCompletedAt;
  final Map<String, String> replacementPreferences;
  final List<String> dismissedReplacementExerciseIds;

  const ProgramMemory({
    this.lastCompletedAt,
    this.replacementPreferences = const {},
    this.dismissedReplacementExerciseIds = const [],
  });

  ProgramMemory withCompletion(DateTime completedAt) => ProgramMemory(
        lastCompletedAt: completedAt,
        replacementPreferences: replacementPreferences,
        dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
      );

  ProgramMemory withReplacement(String exerciseId, String replacementId) {
    final prefs = Map<String, String>.from(replacementPreferences);
    prefs[exerciseId] = replacementId;
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: prefs,
      dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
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
    );
  }

  ProgramMemory clearReplacements() => ProgramMemory(
        lastCompletedAt: lastCompletedAt,
        replacementPreferences: const {},
        dismissedReplacementExerciseIds: const [],
      );

  Map<String, dynamic> toJson() => {
        'lastCompletedAt': lastCompletedAt?.toIso8601String(),
        'replacementPreferences': replacementPreferences,
        'dismissedReplacementExerciseIds': dismissedReplacementExerciseIds,
      };

  factory ProgramMemory.fromJson(Map<String, dynamic> json) {
    final dismissed = List<String>.from(
        json['dismissedReplacementExerciseIds'] as List? ??
            json['dismissedReplacementIds'] as List? ??
            []);
    return ProgramMemory(
      lastCompletedAt: json['lastCompletedAt'] != null
          ? DateTime.parse(json['lastCompletedAt'] as String)
          : null,
      replacementPreferences: Map<String, String>.from(
          json['replacementPreferences'] as Map? ?? {}),
      dismissedReplacementExerciseIds: dismissed,
    );
  }
}
