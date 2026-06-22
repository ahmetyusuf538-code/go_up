import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';
import 'package:go_up/features/workout/presentation/models/workout_phase.dart';
import 'package:go_up/features/workout/presentation/viewmodels/workout_phase_notifier.dart';

void main() {
  group('WorkoutPhaseNotifier', () {
    test('rep exercise does not auto-complete on countdown', () async {
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Push Up',
          defaultSets: 3,
          defaultReps: 12,
        ),
      ];

      final notifier = WorkoutPhaseNotifier(
        exercises: exercises,
        onTimedExerciseCompleted: () {},
      );

      // Skip preparation to enter exercise phase
      notifier.skipPreparation();
      expect(notifier.state.phase, WorkoutPhase.exercise);

      // Wait longer than defaultReps seconds; rep exercise should stay in exercise phase
      await Future<void>.delayed(const Duration(seconds: 2));
      expect(notifier.state.phase, WorkoutPhase.exercise);

      notifier.dispose();
    });

    test('timed exercise calls onTimedExerciseCompleted when countdown ends',
        () async {
      var completed = false;
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Plank',
          defaultSets: 1,
          durationSeconds: 1,
        ),
      ];

      final notifier = WorkoutPhaseNotifier(
        exercises: exercises,
        onTimedExerciseCompleted: () => completed = true,
      );

      notifier.skipPreparation();
      expect(notifier.state.phase, WorkoutPhase.exercise);

      await Future<void>.delayed(const Duration(seconds: 2));
      expect(completed, isTrue);

      notifier.dispose();
    });

    test('pause stops timed countdown and resume continues', () async {
      var completed = false;
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Plank',
          defaultSets: 1,
          durationSeconds: 3,
        ),
      ];

      final notifier = WorkoutPhaseNotifier(
        exercises: exercises,
        onTimedExerciseCompleted: () => completed = true,
      );

      notifier.skipPreparation();
      await Future<void>.delayed(const Duration(seconds: 1));
      final countBeforePause = notifier.state.exerciseCountdown;
      expect(countBeforePause, lessThan(3));

      notifier.pauseExercise();
      expect(notifier.isPaused, isTrue);

      await Future<void>.delayed(const Duration(seconds: 1));
      expect(notifier.state.exerciseCountdown, countBeforePause);
      expect(completed, isFalse);

      notifier.resumeExercise();
      expect(notifier.isPaused, isFalse);

      await Future<void>.delayed(const Duration(seconds: 5));
      expect(completed, isTrue);

      notifier.dispose();
    });

    test('rest duration uses exercise restSeconds', () {
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Squat',
          defaultSets: 2,
          defaultReps: 10,
          restSeconds: 90,
        ),
      ];

      final notifier = WorkoutPhaseNotifier(
        exercises: exercises,
        onTimedExerciseCompleted: () {},
      );

      notifier.skipPreparation();
      notifier.forceCompleteSet();

      expect(notifier.state.phase, WorkoutPhase.rest);
      expect(notifier.state.restCountdown, 90);

      notifier.dispose();
    });

    test('dispose cancels timer and prevents further notifications', () async {
      var completed = false;
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Plank',
          defaultSets: 1,
          durationSeconds: 1,
        ),
      ];

      final notifier = WorkoutPhaseNotifier(
        exercises: exercises,
        onTimedExerciseCompleted: () => completed = true,
      );

      notifier.skipPreparation();
      notifier.dispose();

      await Future<void>.delayed(const Duration(seconds: 2));
      expect(completed, isFalse);
    });

    test('resume restores rest remaining from absolute phase timestamps', () {
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Squat',
          defaultSets: 3,
          defaultReps: 10,
          restSeconds: 60,
        ),
      ];

      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: DateTime.now().subtract(const Duration(seconds: 10)),
        isCompleted: false,
        durationSeconds: 10,
        totalSetsCompleted: 0,
        setLogs: [],
        currentExerciseIndex: 0,
        currentPhase: WorkoutPhase.rest,
        currentSet: 2,
        restCountdown: 60,
        phaseStartedAt: DateTime.now().subtract(const Duration(seconds: 10)),
        activePhaseDurationSeconds: 60,
      );

      final notifier = WorkoutPhaseNotifier.resume(
        session: session,
        exercises: exercises,
        onWorkoutComplete: () {},
        onTimedExerciseCompleted: () {},
      );

      expect(notifier.state.phase, WorkoutPhase.rest);
      expect(notifier.state.restCountdown, inInclusiveRange(49, 51));
      notifier.dispose();
    });
  });
}
