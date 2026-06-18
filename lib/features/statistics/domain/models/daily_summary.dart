class DailySummary {
  final DateTime date;
  final int workoutCount;
  final int exerciseCount;
  final int durationSeconds;

  const DailySummary({
    required this.date,
    this.workoutCount = 0,
    this.exerciseCount = 0,
    this.durationSeconds = 0,
  });

  DailySummary copyWith({
    int? workoutCount,
    int? exerciseCount,
    int? durationSeconds,
  }) =>
      DailySummary(
        date: date,
        workoutCount: workoutCount ?? this.workoutCount,
        exerciseCount: exerciseCount ?? this.exerciseCount,
        durationSeconds: durationSeconds ?? this.durationSeconds,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailySummary &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          workoutCount == other.workoutCount &&
          exerciseCount == other.exerciseCount &&
          durationSeconds == other.durationSeconds;

  @override
  int get hashCode =>
      date.hashCode ^ workoutCount.hashCode ^ exerciseCount.hashCode ^ durationSeconds.hashCode;
}
