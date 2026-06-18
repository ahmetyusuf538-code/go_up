import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/data/json_store.dart';
import 'package:go_up/features/workout/data/repositories/workout_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    JsonStore.clearCache();
  });

  group('WorkoutRepositoryImpl.completeExerciseSets', () {
    test('logs all sets with correct set numbers', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);

      await repo.completeExerciseSets(
        sessionId: session.id,
        exerciseId: 'ex_1',
        reps: 10,
        difficulty: 'normal',
        setsCompleted: 3,
      );

      final updated = await repo.getWorkoutSession(session.id);
      final logs = updated!.setLogs;

      expect(logs, hasLength(3));
      expect(logs.map((l) => l.setNumber).toList(), [1, 2, 3]);
      expect(logs.every((l) => l.exerciseId == 'ex_1'), isTrue);
      expect(logs.every((l) => l.difficulty == 'normal'), isTrue);
    });

    test('logs single set when setsCompleted is 1', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);

      await repo.completeExerciseSets(
        sessionId: session.id,
        exerciseId: 'ex_1',
        reps: 10,
        difficulty: 'easy',
        setsCompleted: 1,
      );

      final updated = await repo.getWorkoutSession(session.id);
      final logs = updated!.setLogs;

      expect(logs, hasLength(1));
      expect(logs.first.setNumber, 1);
    });

    test('does nothing when setsCompleted is 0', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);

      await repo.completeExerciseSets(
        sessionId: session.id,
        exerciseId: 'ex_1',
        reps: 10,
        difficulty: 'normal',
        setsCompleted: 0,
      );

      final updated = await repo.getWorkoutSession(session.id);
      expect(updated!.setLogs, isEmpty);
    });
  });

  group('WorkoutRepositoryImpl.getResumableSession', () {
    test('returns most recent incomplete session', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});

      final resumable = await repo.getResumableSession(1, 1);
      expect(resumable, isNotNull);
      expect(resumable!.id, session.id);
    });

    test('returns null when session is past abandonment TTL', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      final now = DateTime(2026, 6, 18, 12, 0);
      await repo.saveWorkoutSnapshot(
        session.id,
        {'currentExerciseIndex': 1, 'lastSavedAt': now.toIso8601String()},
      );

      final resumable = await repo.getResumableSession(
        1,
        1,
        now: now.add(const Duration(hours: 25)),
      );
      expect(resumable, isNull);
    });

    test('session exactly at TTL boundary is still resumable', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      final now = DateTime(2026, 6, 18, 12, 0);
      await repo.saveWorkoutSnapshot(
        session.id,
        {'currentExerciseIndex': 1, 'lastSavedAt': now.toIso8601String()},
      );

      final resumable = await repo.getResumableSession(
        1,
        1,
        now: now.add(const Duration(hours: 24)),
      );
      expect(resumable, isNotNull);
    });

    test('prefers newer incomplete session over older one', () async {
      final repo = WorkoutRepositoryImpl();
      final older = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(
        older.id,
        {
          'currentExerciseIndex': 1,
          'lastSavedAt': DateTime(2026, 6, 17, 10).toIso8601String(),
        },
      );
      final newer = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(
        newer.id,
        {
          'currentExerciseIndex': 1,
          'lastSavedAt': DateTime(2026, 6, 18, 10).toIso8601String(),
        },
      );

      final resumable = await repo.getResumableSession(
        1,
        1,
        now: DateTime(2026, 6, 18, 11),
      );
      expect(resumable, isNotNull);
      expect(resumable!.id, newer.id);
    });
  });
}
