import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/coaching_engine.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/signal_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart';

UserProfile _defaultProfile() => UserProfile(
      age: 30,
      gender: Gender.male,
      experienceLevel: ExperienceLevel.beginner,
      location: WorkoutLocation.gym,
      goal: Goal.buildMuscle,
      sessionDuration: 45,
      daysPerWeek: 3,
      activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );

CoachingEngine _createEngine() {
  final aggregator = RecommendationAggregator(
    memory: const ProgramMemory(),
  );

  return CoachingEngine(
    evaluators: [
      InactivitySignalEvaluator(),
      ConsistencySignalEvaluator(),
      ProgressionSignalEvaluator(),
      RecoverySignalEvaluator(),
      PlateauSignalEvaluator(),
      VarietySignalEvaluator(),
    ],
    aggregator: aggregator,
  );
}

void main() {
  group('CoachingEngine integration', () {
    test('deterministic output: same context produces identical results twice', () {
      final engine = _createEngine();

      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 14,
        totalPlannedWorkouts: 10,
        completionRate: 0.5,
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(result1.recommendations.length, result2.recommendations.length);
      for (var i = 0; i < result1.recommendations.length; i++) {
        expect(result1.recommendations[i].id, result2.recommendations[i].id);
      }
    });

    test('caps at 3 recommendations', () {
      final engine = _createEngine();

      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 14,
        totalPlannedWorkouts: 10,
        completionRate: 0.5,
      );

      final result = engine.evaluate(context);
      expect(result.recommendations.length, lessThanOrEqualTo(3));
    });
  });
}
