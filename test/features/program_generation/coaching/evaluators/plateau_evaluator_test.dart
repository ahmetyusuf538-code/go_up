import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';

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
  late PlateauSignalEvaluator evaluator;

  setUp(() {
    evaluator = PlateauSignalEvaluator();
  });

  test('low completion rate returns empty', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.5,
      completedPrograms: 3,
      totalAdaptationEvents: 10,
      hardRatio: 0.5,
      levelUpEligible: false,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('low adaptation events returns empty', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.9,
      completedPrograms: 3,
      totalAdaptationEvents: 3,
      hardRatio: 0.5,
      levelUpEligible: false,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('levelUpEligible true returns empty', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.9,
      completedPrograms: 3,
      totalAdaptationEvents: 10,
      hardRatio: 0.5,
      levelUpEligible: true,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('all conditions met returns plateau recommendation', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.9,
      completedPrograms: 3,
      totalAdaptationEvents: 10,
      hardRatio: 0.5,
      levelUpEligible: false,
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'plateau_detected');
    expect(result.first.type, RecommendationType.plateau);
    expect(result.first.priority, 1);
  });
}
