class ExerciseAdaptation {
  final String exerciseId;
  final List<String> recentDifficulties;
  final int lastUsedProgramId;
  final int totalUseCount;

  const ExerciseAdaptation({
    required this.exerciseId,
    this.recentDifficulties = const [],
    this.lastUsedProgramId = 0,
    this.totalUseCount = 0,
  });

  ExerciseAdaptation withAddedDifficulty(String difficulty) {
    final recent = List<String>.from(recentDifficulties);
    recent.add(difficulty);
    if (recent.length > 3) recent.removeAt(0);
    return ExerciseAdaptation(
      exerciseId: exerciseId,
      recentDifficulties: recent,
      lastUsedProgramId: lastUsedProgramId,
      totalUseCount: totalUseCount,
    );
  }

  ExerciseAdaptation withUsage(int programId) {
    return ExerciseAdaptation(
      exerciseId: exerciseId,
      recentDifficulties: recentDifficulties,
      lastUsedProgramId: programId,
      totalUseCount: totalUseCount + 1,
    );
  }

  int get adjustment {
    if (recentDifficulties.length < 3) return 0;
    final easy = recentDifficulties.where((d) => d == 'easy').length;
    final hard = recentDifficulties.where((d) => d == 'hard').length;
    if (easy >= 2) return 1;
    if (hard >= 2) return -1;
    return 0;
  }

  double get weightedDifficulty {
    if (recentDifficulties.isEmpty) return 0;
    double sum = 0;
    for (final d in recentDifficulties) {
      sum += d == 'easy' ? -1 : d == 'hard' ? 1 : 0;
    }
    return sum / recentDifficulties.length;
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'recentDifficulties': recentDifficulties,
        'lastUsedProgramId': lastUsedProgramId,
        'totalUseCount': totalUseCount,
      };

  factory ExerciseAdaptation.fromJson(Map<String, dynamic> json) {
    return ExerciseAdaptation(
      exerciseId: json['exerciseId'] as String,
      recentDifficulties:
          List<String>.from(json['recentDifficulties'] ?? []),
      lastUsedProgramId: json['lastUsedProgramId'] as int? ?? 0,
      totalUseCount: json['totalUseCount'] as int? ?? 0,
    );
  }
}
