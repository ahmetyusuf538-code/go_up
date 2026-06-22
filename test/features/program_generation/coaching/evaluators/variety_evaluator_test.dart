import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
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

void main() {
  late VarietySignalEvaluator evaluator;

  setUp(() {
    evaluator = VarietySignalEvaluator();
  });

  test('less than 3 programs returns empty', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completedPrograms: 2,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('no high-usage exercises returns empty', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completedPrograms: 5,
      adaptations: {
        'chest_press': ExerciseAdaptation(
          exerciseId: 'chest_press',
          totalUseCount: 1,
        ),
      },
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });
}
