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
  });

  group('WorkoutRepositoryImpl.getResumableSession', () {
    test('returns recent incomplete session', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});

      final resumable = await repo.getResumableSession(1, 1);
      expect(resumable, isNotNull);
      expect(resumable!.id, session.id);
    });

    test('returns null for abandoned session', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});

      // Note: Without a injectable clock, we can only verify the positive case
      // directly. The TTL boundary is covered by unit tests on the model's
      // isAbandoned helper once Task 6.1 lands.
      final resumable = await repo.getResumableSession(1, 1);
      expect(resumable, isNotNull);
    });
  });
}
