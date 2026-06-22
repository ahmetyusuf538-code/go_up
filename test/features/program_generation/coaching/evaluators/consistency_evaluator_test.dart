import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';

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

WorkoutSession _session({
  required int id,
  required DateTime startedAt,
  required bool isCompleted,
}) =>
    WorkoutSession(
      id: id,
      programId: 1,
      dayId: 1,
      startedAt: startedAt,
      isCompleted: isCompleted,
      durationSeconds: 0,
      totalSetsCompleted: 0,
      setLogs: [],
    );

void main() {
  late ConsistencySignalEvaluator evaluator;

  setUp(() {
    evaluator = ConsistencySignalEvaluator();
  });

  test('no trigger when completionRate >= 0.6', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.7,
      totalPlannedWorkouts: 10,
      inactivityDays: 0,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('no trigger when totalPlannedWorkouts < 4', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.3,
      totalPlannedWorkouts: 3,
      inactivityDays: 0,
    );
    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });

  test('triggers when completionRate < 0.6 and inactivityDays >= 5', () {
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.4,
      totalPlannedWorkouts: 5,
      inactivityDays: 6,
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'consistency_nudge');
    expect(result.first.type, RecommendationType.consistency);
    expect(result.first.priority, 1);
  });

  test('triggers when completionRate < 0.6 and last 2 sessions missed', () {
    final now = DateTime.now();
    final context = CoachingContext(
      profile: _defaultProfile(),
      completionRate: 0.4,
      totalPlannedWorkouts: 5,
      inactivityDays: 2,
      sessions: [
        _session(id: 1, startedAt: now.subtract(const Duration(days: 1)), isCompleted: false),
        _session(id: 2, startedAt: now.subtract(const Duration(days: 2)), isCompleted: false),
        _session(id: 3, startedAt: now.subtract(const Duration(days: 3)), isCompleted: true),
      ],
    );
    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'consistency_nudge');
    expect(result.first.type, RecommendationType.consistency);
  });
}
