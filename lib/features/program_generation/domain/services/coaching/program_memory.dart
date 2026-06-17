class ProgramMemory {
  final DateTime? lastCompletedAt;
  final Map<String, String> replacementPreferences;
  final List<String> dismissedReplacementIds;

  const ProgramMemory({
    this.lastCompletedAt,
    this.replacementPreferences = const {},
    this.dismissedReplacementIds = const [],
  });

  ProgramMemory withCompletion(DateTime completedAt) => ProgramMemory(
        lastCompletedAt: completedAt,
        replacementPreferences: replacementPreferences,
        dismissedReplacementIds: dismissedReplacementIds,
      );

  ProgramMemory withReplacement(String exerciseId, String replacementId) {
    final prefs = Map<String, String>.from(replacementPreferences);
    prefs[exerciseId] = replacementId;
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: prefs,
      dismissedReplacementIds: dismissedReplacementIds,
    );
  }

  ProgramMemory withDismissedReplacement(String exerciseId) {
    final dismissed = List<String>.from(dismissedReplacementIds);
    if (!dismissed.contains(exerciseId)) dismissed.add(exerciseId);
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: replacementPreferences,
      dismissedReplacementIds: dismissed,
    );
  }

  ProgramMemory clearReplacements() => ProgramMemory(
        lastCompletedAt: lastCompletedAt,
        replacementPreferences: const {},
        dismissedReplacementIds: dismissedReplacementIds,
      );

  Map<String, dynamic> toJson() => {
        'lastCompletedAt': lastCompletedAt?.toIso8601String(),
        'replacementPreferences': replacementPreferences,
        'dismissedReplacementIds': dismissedReplacementIds,
      };

  factory ProgramMemory.fromJson(Map<String, dynamic> json) =>
      ProgramMemory(
        lastCompletedAt: json['lastCompletedAt'] != null
            ? DateTime.parse(json['lastCompletedAt'] as String)
            : null,
        replacementPreferences: Map<String, String>.from(
            json['replacementPreferences'] as Map? ?? {}),
        dismissedReplacementIds:
            List<String>.from(json['dismissedReplacementIds'] as List? ?? []),
      );
}
