import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/data/json_store.dart';
import 'package:go_up/features/workout/data/repositories/workout_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sessionsKey = 'workout_sessions';

Future<void> _setLastSavedAt(String key, int sessionId, DateTime value) async {
  final json = (await JsonStore.get(key, sessionId))!;
  json['lastSavedAt'] = value.toIso8601String();
  await JsonStore.put(key, sessionId, json);
}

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

    test('does nothing when setsCompleted is negative', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);

      await repo.completeExerciseSets(
        sessionId: session.id,
        exerciseId: 'ex_1',
        reps: 10,
        difficulty: 'normal',
        setsCompleted: -1,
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
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});
      await _setLastSavedAt(_sessionsKey, session.id, now);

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
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});
      await _setLastSavedAt(_sessionsKey, session.id, now);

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
      await repo.saveWorkoutSnapshot(older.id, {'currentExerciseIndex': 1});
      await _setLastSavedAt(
        _sessionsKey,
        older.id,
        DateTime(2026, 6, 17, 10),
      );
      final newer = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(newer.id, {'currentExerciseIndex': 1});
      await _setLastSavedAt(
        _sessionsKey,
        newer.id,
        DateTime(2026, 6, 18, 10),
      );

      final resumable = await repo.getResumableSession(
        1,
        1,
        now: DateTime(2026, 6, 18, 11),
      );
      expect(resumable, isNotNull);
      expect(resumable!.id, newer.id);
    });

    test('skips sessions with malformed dates', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});

      final json = (await JsonStore.get(_sessionsKey, session.id))!;
      json['startedAt'] = 'not-a-date';
      json['lastSavedAt'] = 'also-not-a-date';
      await JsonStore.put(_sessionsKey, session.id, json);

      final resumable = await repo.getResumableSession(1, 1);
      expect(resumable, isNull);
    });
  });

  group('WorkoutRepositoryImpl.saveWorkoutSnapshot', () {
    test('saveWorkoutSnapshot ignores caller-provided lastSavedAt', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      final before = DateTime.now();

      await repo.saveWorkoutSnapshot(session.id, {
        'lastSavedAt': DateTime(2000, 1, 1).toIso8601String(),
      });

      final updated = await repo.getWorkoutSession(session.id);
      expect(updated!.lastSavedAt, isNotNull);
      expect(
        updated.lastSavedAt!.isAfter(before) ||
            updated.lastSavedAt!.isAtSameMomentAs(before),
        isTrue,
      );
    });

    test('round-trips phase timestamp fields', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      final now = DateTime(2026, 6, 18, 12, 0);
      await repo.saveWorkoutSnapshot(
        session.id,
        {
          'currentPhase': 'rest',
          'phaseStartedAt': now.toIso8601String(),
          'activePhaseDurationSeconds': 60,
        },
      );

      final updated = await repo.getWorkoutSession(session.id);
      expect(updated!.currentPhase.name, 'rest');
      expect(updated.phaseStartedAt, now);
      expect(updated.activePhaseDurationSeconds, 60);
    });
  });
}
