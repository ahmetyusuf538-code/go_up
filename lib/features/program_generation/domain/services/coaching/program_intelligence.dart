import '../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../../../core/domain/enums.dart';
import '../../../../exercise_library/domain/models/exercise.dart';
import 'coaching_recommendation.dart';
import 'models/recommendation_type.dart';
import 'program_memory.dart';

class ProgramIntelligence {
  ProgramIntelligence._();

  static const _coreCompounds = {
    'ex_legs_001', 'ex_legs_002', 'ex_legs_003',
    'ex_chest_001', 'ex_chest_002',
    'ex_back_001', 'ex_back_003', 'ex_back_005',
  };

  static List<CoachingRecommendation> evaluate({
    required int completedPrograms,
    required ExperienceLevel currentLevel,
    required double lastCompletionRate,
    required double secondLastCompletionRate,
    required Map<String, ExerciseAdaptation> adaptations,
    required String lastDismissedId,
    required ProgramMemory memory,
    required List<Exercise> availableExercises,
    Set<String> recentExerciseIds = const {},
  }) {
    final recommendations = <CoachingRecommendation>[];

    final adv = _checkAdvancement(
      completedPrograms: completedPrograms,
      currentLevel: currentLevel,
      lastRate: lastCompletionRate,
      secondLastRate: secondLastCompletionRate,
    );
    if (adv != null && adv.id != lastDismissedId) {
      recommendations.add(adv);
    }

    final deload = _checkDeload(
      adaptations: adaptations,
      lastCompletionRate: lastCompletionRate,
    );
    if (deload != null && deload.id != lastDismissedId) {
      recommendations.add(deload);
    }

    final replacements = findReplacements(
      adaptations: adaptations,
      memory: memory,
      availableExercises: availableExercises,
      recentExerciseIds: recentExerciseIds,
    );
    recommendations.addAll(replacements);

    return recommendations;
  }

  static List<CoachingRecommendation> findReplacements({
    required Map<String, ExerciseAdaptation> adaptations,
    required ProgramMemory memory,
    required List<Exercise> availableExercises,
    Set<String> recentExerciseIds = const {},
  }) {
    if (memory.replacementPreferences.isNotEmpty) return [];

    final recommendations = <CoachingRecommendation>[];
    final existingIds = {
      for (final r in recommendations) r.exerciseId,
    };

    for (final a in adaptations.values) {
      if (existingIds.contains(a.exerciseId)) continue;
      if (memory.dismissedReplacementExerciseIds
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
        adaptations: adaptations,
        available: availableExercises,
        recentExerciseIds: recentExerciseIds,
      );

      if (replacement != null) {
        recommendations.add(CoachingRecommendation(
          id: 'replace_${a.exerciseId}',
          type: RecommendationType.replacement,
          title: '${hardEx.name} yerine alternatif denemek ister misin?',
          message:
              'Bu harekette surekli zorlandigin goruluyor. "${replacement.name}" senin icin daha uygun olabilir.',
          priority: 2,
          exerciseId: a.exerciseId,
          replacementId: replacement.id,
        ));
        existingIds.add(a.exerciseId);
        break;
      }
    }

    return recommendations;
  }

  static Exercise? _findReplacement({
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

  static CoachingRecommendation? _checkAdvancement({
    required int completedPrograms,
    required ExperienceLevel currentLevel,
    required double lastRate,
    required double secondLastRate,
  }) {
    final avgRate = (lastRate + secondLastRate) / 2;

    if (currentLevel == ExperienceLevel.beginner) {
      if (completedPrograms >= 3 && avgRate >= 0.8) {
        return const CoachingRecommendation(
          id: 'advance_beginner_to_intermediate',
          type: RecommendationType.progression,
          title: 'Intermediate seviyeye gecmeye hazirsin',
          message:
              '3 programi yuksek tamamlanma oraniyla bitirdin. Deneyim seviyeni Intermediate yapmak ister misin?',
          priority: 3,
        );
      }
    }

    if (currentLevel == ExperienceLevel.intermediate) {
      if (completedPrograms >= 5 && avgRate >= 0.8) {
        return const CoachingRecommendation(
          id: 'advance_intermediate_to_advanced',
          type: RecommendationType.progression,
          title: 'Advanced seviyeye gecmeye hazirsin',
          message:
              '5 programi yuksek tamamlanma oraniyla bitirdin. Deneyim seviyeni Advanced yapmak ister misin?',
          priority: 3,
        );
      }
    }

    return null;
  }

  static CoachingRecommendation? _checkDeload({
    required Map<String, ExerciseAdaptation> adaptations,
    required double lastCompletionRate,
  }) {
    if (adaptations.length < 4) return null;

    int hardCount = 0;
    int persistentHardCount = 0;

    for (final a in adaptations.values) {
      if (a.weightedDifficulty > 0.5) {
        hardCount++;
        if (a.totalUseCount >= 3) persistentHardCount++;
      }
    }

    final hardRatio = hardCount / adaptations.length;
    final persistentRatio = persistentHardCount / adaptations.length;

    if ((hardRatio > 0.4 && lastCompletionRate < 0.7) ||
        persistentRatio > 0.3) {
      return const CoachingRecommendation(
        id: 'deload_recommended',
        type: RecommendationType.recovery,
        title: 'Recovery haftasi ister misin?',
        message:
            'Son programda zorlandigin goruluyor. Bir sonraki programina recovery haftasi eklemek toparlanmani hizlandirabilir.',
        priority: 2,
      );
    }

    return null;
  }
}
