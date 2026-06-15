import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../../domain/models/set_log.dart';
import '../../domain/models/workout_session.dart';
import '../../domain/repositories/workout_repository.dart';

final workoutSessionProvider =
    FutureProvider.family<WorkoutSession?, int>((ref, sessionId) async {
  final repository = WorkoutRepositoryImpl();
  return repository.getWorkoutSession(sessionId);
});

final workoutNotifierProvider =
    StateNotifierProvider<WorkoutNotifier, AsyncValue<void>>((ref) {
  return WorkoutNotifier(
    workoutRepository: WorkoutRepositoryImpl(),
  );
});

class WorkoutNotifier extends StateNotifier<AsyncValue<void>> {
  final WorkoutRepository _workoutRepository;

  WorkoutNotifier({
    required WorkoutRepository workoutRepository,
  })  : _workoutRepository = workoutRepository,
        super(const AsyncValue.data(null));

  Future<WorkoutSession> startWorkout(int programId, int dayId) async {
    state = const AsyncValue.loading();
    try {
      final session = await _workoutRepository.startWorkout(programId, dayId);
      state = const AsyncValue.data(null);
      return session;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> completeSet({
    required int sessionId,
    required String exerciseId,
    required int setNumber,
    required int reps,
    double? weight,
  }) async {
    state = const AsyncValue.loading();
    try {
      final setLog = SetLog(
        id: 0,
        sessionId: sessionId,
        exerciseId: exerciseId,
        setNumber: setNumber,
        reps: reps,
        weight: weight,
        completed: true,
        completedAt: DateTime.now(),
      );
      await _workoutRepository.completeSet(setLog);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> completeExercise({
    required int sessionId,
    required String exerciseId,
    required int reps,
    required String difficulty,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _workoutRepository.completeExercise(
        sessionId: sessionId,
        exerciseId: exerciseId,
        reps: reps,
        difficulty: difficulty,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> completeWorkout(int sessionId) async {
    state = const AsyncValue.loading();
    try {
      await _workoutRepository.completeWorkout(sessionId);

      final session = await _workoutRepository.getWorkoutSession(sessionId);
      if (session != null) {
        final adaptRepo = AdaptationRepositoryImpl();
        for (final log in session.setLogs) {
          if (log.difficulty != null) {
            await adaptRepo.recordFeedback(log.exerciseId, log.difficulty!);
          }
        }
      }

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
