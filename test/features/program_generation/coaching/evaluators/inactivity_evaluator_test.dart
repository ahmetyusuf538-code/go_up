import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';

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
  late InactivitySignalEvaluator evaluator;

  setUp(() {
    evaluator = InactivitySignalEvaluator();
  });

  test('no recommendation when inactivityDays < 7', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      inactivityDays: 3,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('soft nudge when inactivityDays >= 7', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      inactivityDays: 7,
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'inactivity_soft');
    expect(result.first.type, RecommendationType.inactivity);
    expect(result.first.priority, 1);
  });

  test('strong nudge when inactivityDays >= 14', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      inactivityDays: 14,
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'inactivity_strong');
    expect(result.first.type, RecommendationType.inactivity);
    expect(result.first.priority, 2);
  });

  test('very strong nudge when inactivityDays >= 30', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      inactivityDays: 30,
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'inactivity_very_strong');
    expect(result.first.type, RecommendationType.inactivity);
    expect(result.first.priority, 3);
  });
}
