import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/program_generation/domain/services/session_composer.dart';
import 'package:go_up/features/program_generation/domain/services/recency_tracker.dart';

class _TestExercise {
  final String id;
  final String movementPattern;
  final bool isCompound;
  final int priority;
  final String category;

  const _TestExercise({
    required this.id,
    required this.movementPattern,
    this.isCompound = false,
    this.priority = 3,
    this.category = 'core',
  });
}

void main() {
  group('SessionComposer.compose', () {
    test('produces deterministic output given same seed and pool', () {
      final pool = [
        _TestExercise(id: 'ex_a', movementPattern: 'push', isCompound: true, priority: 1, category: 'chest'),
        _TestExercise(id: 'ex_b', movementPattern: 'pull', isCompound: true, priority: 1, category: 'back'),
        _TestExercise(id: 'ex_c', movementPattern: 'squat', isCompound: true, priority: 1, category: 'legs'),
        _TestExercise(id: 'ex_d', movementPattern: 'core', category: 'core'),
        _TestExercise(id: 'ex_e', movementPattern: 'mobility', category: 'mobility'),
        _TestExercise(id: 'ex_f', movementPattern: 'lunge', isCompound: true, priority: 2, category: 'legs'),
        _TestExercise(id: 'ex_g', movementPattern: 'hinge', isCompound: true, priority: 1, category: 'legs'),
        _TestExercise(id: 'ex_h', movementPattern: 'push', isCompound: true, priority: 2, category: 'shoulders'),
        _TestExercise(id: 'ex_i', movementPattern: 'pull', isCompound: false, priority: 3, category: 'arms'),
        _TestExercise(id: 'ex_j', movementPattern: 'rotation', category: 'core'),
        _TestExercise(id: 'ex_k', movementPattern: 'carry', category: 'core'),
        _TestExercise(id: 'ex_l', movementPattern: 'lunge', isCompound: true, priority: 2, category: 'legs'),
      ];

      final result1 = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 42, maxExercises: 12,
      );
      final result2 = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 42, maxExercises: 12,
      );

      expect(result1.map((e) => e.id).toList(), result2.map((e) => e.id).toList());
    });

    test('returns 12 exercises when pool is sufficient', () {
      final pool = List.generate(20, (i) => _TestExercise(
        id: 'ex_$i',
        movementPattern: ['push', 'pull', 'squat', 'hinge', 'lunge', 'core', 'mobility'][i % 7],
        isCompound: i < 5, priority: (i % 3) + 1, category: 'core',
      ));
      final result = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 1, maxExercises: 12,
      );
      expect(result.length, 12);
    });

    test('returns 8+ when pool is constrained', () {
      final pool = List.generate(9, (i) => _TestExercise(
        id: 'ex_$i', movementPattern: 'push', isCompound: i < 3,
        priority: (i % 3) + 1, category: 'chest',
      ));
      final result = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 1, maxExercises: 12,
      );
      expect(result.length, greaterThanOrEqualTo(8));
    });

    test('no duplicate exercise IDs', () {
      final pool = List.generate(15, (i) => _TestExercise(
        id: 'ex_$i',
        movementPattern: ['push', 'pull', 'squat', 'core', 'mobility'][i % 5],
        isCompound: i < 4, priority: (i % 3) + 1, category: 'core',
      ));
      final result = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 1, maxExercises: 12,
      );
      final ids = result.map((e) => e.id).toList();
      expect(ids.length, Set.from(ids).length);
    });

    test('respects recency penalty — avoids recent exercises', () {
      final pool = List.generate(15, (i) => _TestExercise(
        id: 'ex_$i',
        movementPattern: ['push', 'pull', 'squat', 'core', 'mobility'][i % 5],
        isCompound: i < 4, priority: (i % 3) + 1, category: 'core',
      ));
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_0', 'ex_1', 'ex_2']);
      final result = SessionComposer.composeStub(
        pool: pool, tracker: tracker, seed: 1, maxExercises: 12,
      );
      final ids = result.map((e) => e.id).toSet();
      expect(ids.contains('ex_0'), isFalse);
      expect(ids.contains('ex_1'), isFalse);
      expect(ids.contains('ex_2'), isFalse);
    });
  });
}
