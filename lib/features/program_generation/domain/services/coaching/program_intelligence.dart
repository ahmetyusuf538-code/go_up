import '../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../../../core/domain/enums.dart';
import '../../../../exercise_library/domain/models/exercise.dart';
import '../../../../onboarding/domain/models/user_profile.dart';
import 'models/coaching_context.dart';
import 'coaching_recommendation.dart';
import 'program_memory.dart';
import 'engine/coaching_engine.dart';
import 'engine/signal_evaluator.dart';
import 'engine/evaluators/behavioral/inactivity_evaluator.dart';
import 'engine/evaluators/behavioral/consistency_evaluator.dart';
import 'engine/evaluators/performance/progression_evaluator.dart';
import 'engine/evaluators/performance/recovery_evaluator.dart';
import 'engine/evaluators/performance/replacement_evaluator.dart';
import 'engine/evaluators/performance/plateau_evaluator.dart';
import 'engine/evaluators/performance/variety_evaluator.dart';
import 'engine/recommendation_aggregator.dart';
import 'engine/exercise_catalog.dart';

@Deprecated('Use CoachingEngine directly instead')
class ProgramIntelligence {
  ProgramIntelligence._();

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
    final profile = UserProfile(
      age: 30,
      gender: Gender.male,
      height: 175,
      weight: 80,
      experienceLevel: currentLevel,
      location: WorkoutLocation.gym,
      goal: Goal.generalHealth,
      sessionDuration: 30,
      daysPerWeek: 3,
      activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );

    final catalog = _ExerciseListCatalog(availableExercises);
    final replacementEvaluator =
        ReplacementSignalEvaluator(exerciseCatalog: catalog);

    final evaluators = <SignalEvaluator>[
      InactivitySignalEvaluator(),
      ConsistencySignalEvaluator(),
      ProgressionSignalEvaluator(),
      RecoverySignalEvaluator(),
      replacementEvaluator,
      PlateauSignalEvaluator(),
      VarietySignalEvaluator(),
    ];

    final engine = CoachingEngine(
      evaluators: evaluators,
      aggregator: RecommendationAggregator(memory: memory),
    );

    final context = CoachingContext.compute(
      profile: profile,
      activeProgram: null,
      sessions: [],
      memory: memory,
      adaptations: adaptations,
      completedPrograms: completedPrograms,
      lastCompletionRate: lastCompletionRate,
      secondLastCompletionRate: secondLastCompletionRate,
      recentExerciseIds: recentExerciseIds,
    );

    return engine.evaluate(context).recommendations;
  }
}

class _ExerciseListCatalog extends ExerciseCatalog {
  final List<Exercise> _exercises;
  _ExerciseListCatalog(this._exercises);

  @override
  List<Exercise> get availableExercises => _exercises;

  @override
  Exercise? getById(String id) {
    try {
      return _exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
