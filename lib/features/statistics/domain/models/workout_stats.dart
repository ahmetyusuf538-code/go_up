class ExerciseUsage {
  final String exerciseId;
  final int count;

  const ExerciseUsage({required this.exerciseId, required this.count});

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'count': count,
      };

  factory ExerciseUsage.fromJson(Map<String, dynamic> json) => ExerciseUsage(
        exerciseId: json['exerciseId'] as String,
        count: json['count'] as int,
      );
}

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

  DailySummary copyWith({int? workoutCount, int? exerciseCount, int? durationSeconds}) =>
      DailySummary(
        date: date,
        workoutCount: workoutCount ?? this.workoutCount,
        exerciseCount: exerciseCount ?? this.exerciseCount,
        durationSeconds: durationSeconds ?? this.durationSeconds,
      );
}

class WorkoutStats {
  final int totalWorkouts;
  final int thisWeekWorkouts;
  final int currentStreak;
  final int totalExercises;
  final int totalDurationSeconds;
  final Map<String, int> difficultyCounts;
  final List<ExerciseUsage> topExercises;
  final List<DailySummary> last7Days;
  final List<DailySummary> last30Days;

  const WorkoutStats({
    this.totalWorkouts = 0,
    this.thisWeekWorkouts = 0,
    this.currentStreak = 0,
    this.totalExercises = 0,
    this.totalDurationSeconds = 0,
    this.difficultyCounts = const {},
    this.topExercises = const [],
    this.last7Days = const [],
    this.last30Days = const [],
  });

  bool get isEmpty =>
      totalWorkouts == 0 && totalExercises == 0 && currentStreak == 0;
}
