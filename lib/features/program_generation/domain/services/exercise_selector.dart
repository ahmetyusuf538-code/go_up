import '../../../../core/domain/enums.dart';
import '../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../models/program_exercise.dart';
import 'program_config.dart';
import 'rules/split_rules.dart';

abstract class ExerciseScorer {
  double score(Exercise exercise, Set<MuscleGroup> targetMuscles,
      MovementPattern? lastPattern, Set<String> recentlySelected,
      {Map<String, ExerciseAdaptation>? adaptations});
}

class DefaultExerciseScorer implements ExerciseScorer {
  @override
  double score(Exercise exercise, Set<MuscleGroup> targetMuscles,
      MovementPattern? lastPattern, Set<String> recentlySelected,
      {Map<String, ExerciseAdaptation>? adaptations}) {
    var s = 0.0;

    if (exercise.primaryMuscles.any((m) => targetMuscles.contains(m))) {
      s += 10;
    }
    if (exercise.isCompound) s += 5;
    s += (6 - exercise.priority).toDouble();

    if (lastPattern != null && exercise.movementPattern != lastPattern) {
      s += 3;
    }

    if (recentlySelected.contains(exercise.id)) {
      s -= 8;
    }

    final adaptation = adaptations?[exercise.id];
    if (adaptation != null) {
      final repeatPenalty = adaptation.totalUseCount <= 2 ? 3 : 1;
      s -= repeatPenalty.toDouble();
    }

    return s;
  }
}

class ExerciseSelector {
  final List<Exercise> _available;
  final ExerciseScorer _scorer;
  final Set<String> _recentlySelected = {};
  final Map<String, ExerciseAdaptation> _adaptations;

  ExerciseSelector(this._available,
      {ExerciseScorer? scorer,
      Map<String, ExerciseAdaptation>? adaptations})
      : _scorer = scorer ?? DefaultExerciseScorer(),
        _adaptations = adaptations ?? {};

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

  List<Exercise> availableForDay(String focus) {
    final muscleKeys = SplitRules.getMuscleGroupKeys(focus);
    final targetMuscles = <MuscleGroup>{};
    for (final key in muscleKeys) {
      try {
        targetMuscles.add(MuscleGroup.values.byName(_toCamel(key)));
      } catch (_) {}
    }
    if (targetMuscles.isEmpty) return [];

    return _available
        .where((e) =>
            e.category != ExerciseCategory.mobility &&
            e.primaryMuscles.any((m) => targetMuscles.contains(m)))
        .toList();
  }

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
            e.category != ExerciseCategory.mobility &&
            e.primaryMuscles.any((m) => targetMuscles.contains(m)))
        .toList();

    if (candidates.isEmpty) return [];

    final selected = <ProgramExercise>[];
    final remaining = List<Exercise>.from(candidates);
    final usedMuscleGroups = <MuscleGroup>{};
    MovementPattern? lastPattern;

    while (selected.length < maxCount && remaining.isNotEmpty) {
      _scoreSort(remaining, targetMuscles, lastPattern);

      final ex = _pickWithDiversity(
          remaining, usedMuscleGroups, targetMuscles, maxCount);

      remaining.remove(ex);
      _recentlySelected.add(ex.id);
      lastPattern = ex.movementPattern;
      usedMuscleGroups.addAll(ex.primaryMuscles);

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

  void _scoreSort(List<Exercise> exercises,
      Set<MuscleGroup> targetMuscles, MovementPattern? lastPattern) {
    exercises.sort((a, b) => _scorer
        .score(b, targetMuscles, lastPattern, _recentlySelected,
            adaptations: _adaptations)
        .compareTo(_scorer.score(a, targetMuscles, lastPattern,
            _recentlySelected, adaptations: _adaptations)));
  }

  Exercise _pickWithDiversity(List<Exercise> sorted, Set<MuscleGroup> used,
      Set<MuscleGroup> target, int maxCount) {
    final uncovered = target.where((m) => !used.contains(m)).toSet();

    if (uncovered.isNotEmpty &&
        sorted.any((e) =>
            e.primaryMuscles.any((m) => uncovered.contains(m)))) {
      for (final ex in sorted) {
        if (ex.primaryMuscles.any((m) => uncovered.contains(m))) {
          return ex;
        }
      }
    }

    return sorted.first;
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
