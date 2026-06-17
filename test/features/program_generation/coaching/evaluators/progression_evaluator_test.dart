import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';

UserProfile _beginnerProfile() => UserProfile(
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

UserProfile _intermediateProfile() => UserProfile(
      age: 30,
      gender: Gender.male,
      experienceLevel: ExperienceLevel.intermediate,
      location: WorkoutLocation.gym,
      goal: Goal.buildMuscle,
      sessionDuration: 45,
      daysPerWeek: 3,
      activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );

void main() {
  late ProgressionSignalEvaluator evaluator;

  setUp(() {
    evaluator = ProgressionSignalEvaluator();
  });

  test('beginner <3 programs returns empty', () {
    final context = CoachingContext(
      profile: _beginnerProfile(),
      completedPrograms: 2,
      lastCompletionRate: 0.9,
      secondLastCompletionRate: 0.9,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('beginner >=3 programs, avgRate >= 0.8 returns progression recommendation', () {
    final context = CoachingContext(
      profile: _beginnerProfile(),
      completedPrograms: 3,
      lastCompletionRate: 0.9,
      secondLastCompletionRate: 0.9,
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'advance_beginner_to_intermediate');
    expect(result.first.type, RecommendationType.progression);
    expect(result.first.priority, 2);
  });

  test('intermediate <5 programs returns empty', () {
    final context = CoachingContext(
      profile: _intermediateProfile(),
      completedPrograms: 4,
      lastCompletionRate: 0.9,
      secondLastCompletionRate: 0.9,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('intermediate >=5 programs, avgRate >= 0.8 returns progression recommendation', () {
    final context = CoachingContext(
      profile: _intermediateProfile(),
      completedPrograms: 5,
      lastCompletionRate: 0.9,
      secondLastCompletionRate: 0.9,
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'advance_intermediate_to_advanced');
    expect(result.first.type, RecommendationType.progression);
    expect(result.first.priority, 2);
  });

  test('beginner >=3 programs but low rates returns empty', () {
    final context = CoachingContext(
      profile: _beginnerProfile(),
      completedPrograms: 3,
      lastCompletionRate: 0.5,
      secondLastCompletionRate: 0.6,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });
}
