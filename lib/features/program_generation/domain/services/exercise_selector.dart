import '../../../../core/domain/enums.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../models/program_exercise.dart';
import 'program_config.dart';
import 'rules/split_rules.dart';

abstract class ExerciseScorer {
  double score(Exercise exercise, Set<MuscleGroup> targetMuscles,
      MovementPattern? lastPattern);
}

class DefaultExerciseScorer implements ExerciseScorer {
  @override
  double score(Exercise exercise, Set<MuscleGroup> targetMuscles,
      MovementPattern? lastPattern) {
    var s = 0.0;

    if (exercise.primaryMuscles.any((m) => targetMuscles.contains(m))) {
      s += 10;
    }
    if (exercise.isCompound) s += 5;
    s += (6 - exercise.priority).toDouble();

    if (lastPattern != null && exercise.movementPattern != lastPattern) {
      s += 3;
    }

    return s;
  }
}

class ExerciseSelector {
  final List<Exercise> _available;
  final ExerciseScorer _scorer;

  ExerciseSelector(this._available, {ExerciseScorer? scorer})
      : _scorer = scorer ?? DefaultExerciseScorer();

  List<Exercise> get warmupCandidates => _available
      .where((e) =>
          e.category == ExerciseCategory.mobility &&
          e.difficulty == DifficultyLevel.beginner)
      .take(ProgramConfig.warmupCount)
      .toList();

  List<Exercise> get cooldownCandidates => _available
      .where((e) =>
          e.category == ExerciseCategory.mobility && e.priority >= 3)
      .take(ProgramConfig.cooldownCount)
      .toList();

  List<ProgramExercise> selectForDay(String focus, int maxCount, int sets,
      String reps, int restSeconds) {
    final muscleKeys = SplitRules.getMuscleGroupKeys(focus);
    final targetMuscles = <MuscleGroup>{};
    for (final key in muscleKeys) {
      try {
        targetMuscles.add(MuscleGroup.values.byName(_toCamel(key)));
      } catch (_) {}
    }
    if (targetMuscles.isEmpty) return [];

    final candidates = _available
        .where((e) =>
            e.primaryMuscles.any((m) => targetMuscles.contains(m)))
        .toList();

    if (candidates.isEmpty) return [];

    final selected = <ProgramExercise>[];
    final remaining = List<Exercise>.from(candidates);
    MovementPattern? lastPattern;

    while (selected.length < maxCount && remaining.isNotEmpty) {
      remaining.sort((a, b) =>
          _scorer.score(b, targetMuscles, lastPattern)
              .compareTo(_scorer.score(a, targetMuscles, lastPattern)));

      final ex = remaining.removeAt(0);
      lastPattern = ex.movementPattern;

      selected.add(ProgramExercise(
        id: 0,
        dayId: 0,
        exercise: ex,
        order: selected.length,
        sets: sets,
        reps: reps,
        restSeconds: restSeconds,
        phase: 'main',
      ));
    }
    return selected;
  }

  static String _toCamel(String snake) {
    final parts = snake.toLowerCase().split('_');
    if (parts.isEmpty) return '';
    return parts[0] +
        parts
            .skip(1)
            .map((p) => p[0].toUpperCase() + p.substring(1))
            .join();
  }
}
