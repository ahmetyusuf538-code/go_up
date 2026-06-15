class ExerciseAdaptation {
  final String exerciseId;
  final List<String> recentDifficulties;

  const ExerciseAdaptation({
    required this.exerciseId,
    this.recentDifficulties = const [],
  });

  ExerciseAdaptation withAddedDifficulty(String difficulty) {
    final recent = List<String>.from(recentDifficulties);
    recent.add(difficulty);
    if (recent.length > 3) recent.removeAt(0);
    return ExerciseAdaptation(
        exerciseId: exerciseId, recentDifficulties: recent);
  }

  int get adjustment {
    if (recentDifficulties.length < 3) return 0;
    final easy = recentDifficulties.where((d) => d == 'easy').length;
    final hard = recentDifficulties.where((d) => d == 'hard').length;
    if (easy >= 2) return 1;
    if (hard >= 2) return -1;
    return 0;
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'recentDifficulties': recentDifficulties,
      };

  factory ExerciseAdaptation.fromJson(Map<String, dynamic> json) {
    return ExerciseAdaptation(
      exerciseId: json['exerciseId'] as String,
      recentDifficulties: List<String>.from(json['recentDifficulties'] ?? []),
    );
  }
}
