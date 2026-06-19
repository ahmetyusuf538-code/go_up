import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  group('WorkoutSession.isAbandoned', () {
    test('returns true when lastSavedAt is past TTL', () {
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: DateTime(2026, 6, 17, 10),
        isCompleted: false,
        durationSeconds: 0,
        totalSetsCompleted: 0,
        setLogs: [],
        lastSavedAt: DateTime(2026, 6, 17, 10),
      );

      expect(
        session.isAbandoned(DateTime(2026, 6, 18, 11)),
        isTrue,
      );
    });

    test('returns false when lastSavedAt is within TTL', () {
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: DateTime(2026, 6, 18, 10),
        isCompleted: false,
        durationSeconds: 0,
        totalSetsCompleted: 0,
        setLogs: [],
        lastSavedAt: DateTime(2026, 6, 18, 10),
      );

      expect(
        session.isAbandoned(DateTime(2026, 6, 18, 11)),
        isFalse,
      );
    });

    test('session exactly at TTL boundary is not abandoned', () {
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: DateTime(2026, 6, 17, 11),
        isCompleted: false,
        durationSeconds: 0,
        totalSetsCompleted: 0,
        setLogs: [],
        lastSavedAt: DateTime(2026, 6, 17, 11),
      );

      expect(
        session.isAbandoned(DateTime(2026, 6, 18, 11)),
        isFalse,
      );
    });

    test('falls back to startedAt when lastSavedAt is null', () {
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: DateTime(2026, 6, 17, 10),
        isCompleted: false,
        durationSeconds: 0,
        totalSetsCompleted: 0,
        setLogs: [],
      );

      expect(
        session.isAbandoned(DateTime(2026, 6, 18, 11)),
        isTrue,
      );
    });

    test('respects custom TTL', () {
      final session = WorkoutSession(
        id: 1,
        programId: 1,
        dayId: 1,
        startedAt: DateTime(2026, 6, 18, 9),
        isCompleted: false,
        durationSeconds: 0,
        totalSetsCompleted: 0,
        setLogs: [],
        lastSavedAt: DateTime(2026, 6, 18, 9),
      );

      expect(
        session.isAbandoned(
          DateTime(2026, 6, 18, 10),
          ttl: const Duration(minutes: 30),
        ),
        isTrue,
      );
    });
  });
}
