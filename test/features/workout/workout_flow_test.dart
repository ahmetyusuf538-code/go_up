import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:go_up/features/workout/data/models/set_log_entity.dart';
import 'package:go_up/features/workout/data/models/workout_session_entity.dart';
import 'package:go_up/features/workout/data/repositories/workout_repository_impl.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/repositories/workout_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late WorkoutRepository repository;
  late Isar isar;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('isar_test_');
    final isarDllPath = r'C:\Users\AP Teknik Birim\AppData\Local\Pub\Cache\hosted\pub.dev\isar_flutter_libs-3.1.0+1\windows\isar.dll';
    final targetDll = File('isar.dll');
    if (!targetDll.existsSync()) {
      await File(isarDllPath).copy(targetDll.path);
    }
    await Isar.initializeIsarCore(download: false);
    isar = await Isar.open(
      [
        WorkoutSessionEntitySchema,
        SetLogEntitySchema,
      ],
      directory: tempDir.path,
    );
    repository = WorkoutRepositoryImpl(isar: Future.value(isar));
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    await tempDir.delete(recursive: true);
  });

  group('WorkoutRepositoryImpl', () {
    test('startWorkout creates session', () async {
      final session = await repository.startWorkout(1, 2);

      expect(session.id, isNotNull);
      expect(session.programId, 1);
      expect(session.dayId, 2);
      expect(session.isCompleted, false);
      expect(session.durationSeconds, 0);
      expect(session.totalSetsCompleted, 0);
      expect(session.setLogs, isEmpty);
    });

    test('completeSet saves set log', () async {
      final session = await repository.startWorkout(1, 2);

      final setLog = SetLog(
        id: 0,
        sessionId: session.id,
        exerciseId: 'ex_legs_001',
        setNumber: 1,
        reps: 10,
        weight: 80.0,
        completed: true,
        completedAt: DateTime.now(),
      );

      await repository.completeSet(setLog);

      final updatedSession = await repository.getWorkoutSession(session.id);
      expect(updatedSession, isNotNull);
      expect(updatedSession!.setLogs.length, 1);
      expect(updatedSession.setLogs.first.exerciseId, 'ex_legs_001');
      expect(updatedSession.setLogs.first.reps, 10);
      expect(updatedSession.setLogs.first.weight, 80.0);
      expect(updatedSession.setLogs.first.completed, true);
    });

    test('completeWorkout marks session completed', () async {
      final session = await repository.startWorkout(1, 2);

      final setLog = SetLog(
        id: 0,
        sessionId: session.id,
        exerciseId: 'ex_legs_001',
        setNumber: 1,
        reps: 10,
        weight: 80.0,
        completed: true,
        completedAt: DateTime.now(),
      );
      await repository.completeSet(setLog);

      await repository.completeWorkout(session.id);

      final updatedSession = await repository.getWorkoutSession(session.id);
      expect(updatedSession, isNotNull);
      expect(updatedSession!.isCompleted, true);
      expect(updatedSession.completedAt, isNotNull);
      expect(updatedSession.durationSeconds, greaterThanOrEqualTo(0));
      expect(updatedSession.totalSetsCompleted, 1);
    });

    test('getWorkoutSession returns session', () async {
      final session = await repository.startWorkout(1, 2);

      final fetched = await repository.getWorkoutSession(session.id);
      expect(fetched, isNotNull);
      expect(fetched!.id, session.id);
      expect(fetched.programId, 1);
      expect(fetched.dayId, 2);
    });
  });
}
