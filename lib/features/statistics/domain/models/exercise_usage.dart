class ExerciseUsage {
  final String exerciseId;
  final int count;

  const ExerciseUsage({required this.exerciseId, required this.count});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseUsage &&
          runtimeType == other.runtimeType &&
          exerciseId == other.exerciseId &&
          count == other.count;

  @override
  int get hashCode => exerciseId.hashCode ^ count.hashCode;
}
