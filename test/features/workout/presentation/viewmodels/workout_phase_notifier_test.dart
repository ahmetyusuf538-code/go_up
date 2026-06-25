import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';
import 'package:go_up/features/workout/presentation/models/workout_phase.dart';
import 'package:go_up/features/workout/presentation/services/session_clock.dart';
import 'package:go_up/features/workout/presentation/viewmodels/workout_phase_notifier.dart';

void main() {
  group('WorkoutPhaseNotifier', () {
    DateTime frozenTime = DateTime(2026, 6, 18, 12, 0, 0);
    DateTime clock() => frozenTime;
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

      final clock = SessionClock();
      notifier.attachClock(clock);
      clock.start();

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

      final clock = SessionClock();
      notifier.attachClock(clock);
      clock.start();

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

      final clock = SessionClock();
      notifier.attachClock(clock);
      clock.start();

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

      frozenTime = DateTime(2026, 6, 18, 12, 0, 10);
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: frozenTime.subtract(const Duration(seconds: 10)),
        isCompleted: false,
        durationSeconds: 10,
        totalSetsCompleted: 0,
        setLogs: [],
        currentExerciseIndex: 0,
        currentPhase: WorkoutPhase.rest,
        currentSet: 2,
        restCountdown: 60,
        phaseStartedAt: frozenTime.subtract(const Duration(seconds: 10)),
        activePhaseDurationSeconds: 60,
      );

      final notifier = WorkoutPhaseNotifier.resume(
        session: session,
        exercises: exercises,
        onWorkoutComplete: () {},
        onTimedExerciseCompleted: () {},
        clock: clock,
      );

      expect(notifier.state.phase, WorkoutPhase.rest);
      expect(notifier.state.restCountdown, 50);
      notifier.dispose();
    });

    test('resume does not drain countdown when session is paused', () {
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Squat',
          defaultSets: 3,
          defaultReps: 10,
          restSeconds: 60,
        ),
      ];

      frozenTime = DateTime(2026, 6, 18, 12, 0, 10);
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: frozenTime.subtract(const Duration(seconds: 10)),
        isCompleted: false,
        durationSeconds: 10,
        totalSetsCompleted: 0,
        setLogs: [],
        currentExerciseIndex: 0,
        currentPhase: WorkoutPhase.rest,
        currentSet: 2,
        restCountdown: 60,
        phaseStartedAt: frozenTime.subtract(const Duration(seconds: 10)),
        activePhaseDurationSeconds: 60,
        isPaused: true,
      );

      final notifier = WorkoutPhaseNotifier.resume(
        session: session,
        exercises: exercises,
        onWorkoutComplete: () {},
        onTimedExerciseCompleted: () {},
        clock: clock,
      );

      expect(notifier.state.restCountdown, 60);
      notifier.dispose();
    });

    test('resume falls back to fast-forward when phase timestamps are missing',
        () {
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Squat',
          defaultSets: 3,
          defaultReps: 10,
          restSeconds: 60,
        ),
      ];

      frozenTime = DateTime(2026, 6, 18, 12, 0, 5);
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: frozenTime.subtract(const Duration(seconds: 10)),
        lastSavedAt: frozenTime.subtract(const Duration(seconds: 5)),
        isCompleted: false,
        durationSeconds: 10,
        totalSetsCompleted: 0,
        setLogs: [],
        currentExerciseIndex: 0,
        currentPhase: WorkoutPhase.rest,
        currentSet: 2,
        restCountdown: 60,
      );

      final notifier = WorkoutPhaseNotifier.resume(
        session: session,
        exercises: exercises,
        onWorkoutComplete: () {},
        onTimedExerciseCompleted: () {},
        clock: clock,
      );

      expect(notifier.state.restCountdown, 55);
      notifier.dispose();
    });

    test('manual pause survives background/foreground cycle', () {
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Plank',
          defaultSets: 1,
          durationSeconds: 5,
        ),
      ];

      final notifier = WorkoutPhaseNotifier(
        exercises: exercises,
        onTimedExerciseCompleted: () {},
      );

      notifier.skipPreparation();
      notifier.pauseExercise(); // background: false (default) — user tap
      expect(notifier.isPaused, isTrue);

      // Simulate app going to background
      notifier.pauseExercise(background: true);
      // Already paused, should not change
      expect(notifier.isPaused, isTrue);

      // Simulate app returning to foreground
      notifier.handleAppForegrounded();
      // Should STILL be paused because original pause was manual
      expect(notifier.isPaused, isTrue);

      notifier.dispose();
    });

    test('background pause auto-resumes on foreground', () {
      final exercises = [
        const WorkoutExerciseData(
          id: 'ex_1',
          name: 'Plank',
          defaultSets: 1,
          durationSeconds: 5,
        ),
      ];

      final notifier = WorkoutPhaseNotifier(
        exercises: exercises,
        onTimedExerciseCompleted: () {},
      );

      notifier.skipPreparation();
      // Simulate app going to background
      notifier.pauseExercise(background: true);
      expect(notifier.isPaused, isTrue);

      // Simulate app returning to foreground
      notifier.handleAppForegrounded();
      expect(notifier.isPaused, isFalse);

      notifier.dispose();
    });

    test('restSecondsOverride overrides per-exercise restSeconds', () {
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
        restSecondsOverride: 45,
      );

      notifier.skipPreparation();
      notifier.forceCompleteSet();

      expect(notifier.state.phase, WorkoutPhase.rest);
      expect(notifier.state.restCountdown, 45);

      notifier.dispose();
    });

    test('restSecondsOverride null uses per-exercise restSeconds', () {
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
  });
}
