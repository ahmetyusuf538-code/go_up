import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';
import '../../exercise_catalog.dart';
import '../../../../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../../../../../exercise_library/domain/models/exercise.dart';
import '../../../../../../../../core/domain/enums.dart';

class ReplacementSignalEvaluator extends SignalEvaluator {
  final ExerciseCatalog exerciseCatalog;

  ReplacementSignalEvaluator({required this.exerciseCatalog});

  static const _coreCompounds = {
    'ex_legs_001',
    'ex_legs_002',
    'ex_legs_003',
    'ex_chest_001',
    'ex_chest_002',
    'ex_back_001',
    'ex_back_003',
    'ex_back_005',
  };

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.memory.replacementPreferences.isNotEmpty) return [];

    final availableExercises = exerciseCatalog.availableExercises;

    for (final a in context.adaptations.values) {
      if (context.memory.dismissedReplacementExerciseIds
          .contains(a.exerciseId)) {
        continue;
      }

      final isCoreCompound = _coreCompounds.contains(a.exerciseId);
      double threshold = isCoreCompound ? 0.75 : 0.5;

      if (a.weightedDifficulty <= threshold) continue;
      if (a.totalUseCount < 2) continue;

      if (isCoreCompound && a.totalUseCount < 3) continue;

      final hardEx = availableExercises.firstWhere(
        (e) => e.id == a.exerciseId,
        orElse: () => availableExercises.first,
      );

      final replacement = _findReplacement(
        hardExercise: hardEx,
        adaptations: context.adaptations,
        available: availableExercises,
        recentExerciseIds: context.recentExerciseIds,
      );

      if (replacement != null) {
        return [
          CoachingRecommendation(
            id: 'replace_${a.exerciseId}',
            type: RecommendationType.replacement,
            title: '${hardEx.name} yerine alternatif denemek ister misin?',
            message:
                'Bu harekette surekli zorlandigin goruluyor. "${replacement.name}" senin icin daha uygun olabilir.',
            priority: 2,
            exerciseId: a.exerciseId,
            replacementId: replacement.id,
          ),
        ];
      }
    }

    return [];
  }

  Exercise? _findReplacement({
    required Exercise hardExercise,
    required Map<String, ExerciseAdaptation> adaptations,
    required List<Exercise> available,
    Set<String> recentExerciseIds = const {},
  }) {
    for (final repId in hardExercise.replacementExercises) {
      final candidate = available.firstWhere(
        (e) => e.id == repId,
        orElse: () => available.first,
      );
      if (candidate.id == hardExercise.id) continue;
      if (candidate.equipment == hardExercise.equipment ||
          _canUseEquipment(candidate.equipment, hardExercise.equipment)) {
        return candidate;
      }
    }

    final candidates = available.where((e) =>
        e.id != hardExercise.id &&
        e.category == hardExercise.category &&
        e.movementPattern != hardExercise.movementPattern &&
        e.primaryMuscles.any(
            (m) => hardExercise.primaryMuscles.contains(m)) &&
        (e.equipment == hardExercise.equipment ||
            _canUseEquipment(e.equipment, hardExercise.equipment)));

    if (candidates.isEmpty) return null;

    final scored = candidates.map((e) {
      var s = (6 - e.priority).toDouble();
      if (e.isCompound) s += 3;
      final adaptation = adaptations[e.id];
      if (adaptation != null && adaptation.totalUseCount == 0) s += 2;
      if (recentExerciseIds.isNotEmpty &&
          !recentExerciseIds.contains(e.id)) {
        s += 1;
      }
      return (exercise: e, score: s);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.first.exercise;
  }

  static bool _canUseEquipment(
      EquipmentType candidate, EquipmentType original) {
    final flexible = {
      EquipmentType.bodyweight,
      EquipmentType.dumbbell,
      EquipmentType.resistanceBand,
    };
    return flexible.contains(candidate) && flexible.contains(original);
  }
}
