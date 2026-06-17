import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';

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

ExerciseAdaptation _hardAdaptation(String id) => ExerciseAdaptation(
      exerciseId: id,
      recentDifficulties: ['hard', 'hard', 'hard'],
      totalUseCount: 3,
    );

ExerciseAdaptation _easyAdaptation(String id) => ExerciseAdaptation(
      exerciseId: id,
      recentDifficulties: ['easy', 'easy'],
      totalUseCount: 1,
    );

void main() {
  late RecoverySignalEvaluator evaluator;

  setUp(() {
    evaluator = RecoverySignalEvaluator();
  });

  test('<4 adaptations returns empty', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      adaptations: {
        'ex1': _hardAdaptation('ex1'),
        'ex2': _hardAdaptation('ex2'),
        'ex3': _hardAdaptation('ex3'),
      },
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('hard ratio > 0.4 + low completion triggers recovery', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.5,
      hardRatio: 0.75,
      adaptations: {
        'ex1': _hardAdaptation('ex1'),
        'ex2': _hardAdaptation('ex2'),
        'ex3': _hardAdaptation('ex3'),
        'ex4': _hardAdaptation('ex4'),
      },
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'deload_recommended');
    expect(result.first.type, RecommendationType.recovery);
    expect(result.first.priority, 2);
  });

  test('high persistent ratio triggers recovery', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.9,
      hardRatio: 0.2,
      adaptations: {
        'ex1': _hardAdaptation('ex1'),
        'ex2': _hardAdaptation('ex2'),
        'ex3': _easyAdaptation('ex3'),
        'ex4': _easyAdaptation('ex4'),
      },
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'deload_recommended');
    expect(result.first.type, RecommendationType.recovery);
    expect(result.first.priority, 2);
  });
}
