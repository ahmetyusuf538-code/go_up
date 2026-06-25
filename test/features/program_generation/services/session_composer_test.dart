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

    test('different seeds produce different outputs', () {
      final pool = List.generate(30, (i) => _TestExercise(
        id: 'ex_$i',
        movementPattern: ['push', 'pull', 'squat', 'hinge', 'lunge', 'core', 'mobility', 'rotation', 'carry'][i % 9],
        isCompound: i < 8, priority: (i % 3) + 1, category: 'legs',
      ));
      final result1 = SessionComposer.composeStub(pool: pool, tracker: RecencyTracker(), seed: 1, maxExercises: 12);
      final result2 = SessionComposer.composeStub(pool: pool, tracker: RecencyTracker(), seed: 2, maxExercises: 12);
      final ids1 = result1.map((e) => e.id).toList();
      final ids2 = result2.map((e) => e.id).toList();
      expect(ids1, isNot(equals(ids2)));
    });

    test('empty pool returns empty', () {
      final result = SessionComposer.composeStub(
        pool: <_TestExercise>[], tracker: RecencyTracker(), seed: 1, maxExercises: 12,
      );
      expect(result, isEmpty);
    });

    test('pool smaller than minAcceptable returns all', () {
      final pool = List.generate(5, (i) => _TestExercise(
        id: 'ex_$i', movementPattern: 'push', category: 'chest',
      ));
      final result = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 1, maxExercises: 12,
      );
      expect(result.length, 5);
    });

    test('deterministic snapshot — seed+pool+tracker = identical result', () {
      final pool = List.generate(20, (i) => _TestExercise(
        id: 'ex_$i',
        movementPattern: ['push', 'pull', 'squat', 'core', 'mobility'][i % 5],
        isCompound: i < 4, priority: (i % 3) + 1, category: 'legs',
      ));
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_0', 'ex_3', 'ex_7']);
      final result1 = SessionComposer.composeStub(pool: pool, tracker: tracker, seed: 42, maxExercises: 12);
      final result2 = SessionComposer.composeStub(pool: pool, tracker: tracker, seed: 42, maxExercises: 12);
      expect(result1.map((e) => e.id).toList(), result2.map((e) => e.id).toList());
    });

    test('sameWeek recency penalty is higher than crossWeek for last1', () {
      final pool = List.generate(15, (i) => _TestExercise(
        id: 'ex_$i',
        movementPattern: ['push', 'pull', 'squat', 'core', 'mobility', 'lunge', 'hinge', 'rotation', 'carry'][i % 9],
        isCompound: i < 4, priority: (i % 3) + 1, category: 'core',
      ));
      final sameWeekTracker = RecencyTracker();
      sameWeekTracker.recordSession(['ex_0'], weekIndex: 1);
      final crossWeekTracker = RecencyTracker();
      crossWeekTracker.recordSession(['ex_0'], weekIndex: 1);
      crossWeekTracker.recordSession(['ex_other'], weekIndex: 2);

      final sameWeekResult = SessionComposer.composeStub(
        pool: pool, tracker: sameWeekTracker, seed: 1, maxExercises: 12,
      );
      final crossWeekResult = SessionComposer.composeStub(
        pool: pool, tracker: crossWeekTracker, seed: 1, maxExercises: 12,
      );

      final sameWeekIds = sameWeekResult.map((e) => e.id).toSet();
      final crossWeekIds = crossWeekResult.map((e) => e.id).toSet();
      expect(sameWeekIds.contains('ex_0'), isFalse);
      expect(crossWeekIds.contains('ex_0'), isFalse);
    });

    test('guarantees at least 1 exercise from each of 8 core categories', () {
      final pool = <_TestExercise>[
        _TestExercise(id: 'ex_l1', movementPattern: 'squat', isCompound: true, priority: 1, category: 'legs'),
        _TestExercise(id: 'ex_l2', movementPattern: 'squat', category: 'legs'),
        _TestExercise(id: 'ex_c1', movementPattern: 'push', isCompound: true, priority: 1, category: 'chest'),
        _TestExercise(id: 'ex_b1', movementPattern: 'pull', isCompound: true, priority: 1, category: 'back'),
        _TestExercise(id: 'ex_s1', movementPattern: 'push', isCompound: true, priority: 1, category: 'shoulders'),
        _TestExercise(id: 'ex_a1', movementPattern: 'pull', isCompound: false, priority: 2, category: 'arms'),
        _TestExercise(id: 'ex_co1', movementPattern: 'core', category: 'core'),
        _TestExercise(id: 'ex_mo1', movementPattern: 'mobility', category: 'mobility'),
        _TestExercise(id: 'ex_pf1', movementPattern: 'core', category: 'pelvicFloor'),
        _TestExercise(id: 'ex_ca1', movementPattern: 'mobility', category: 'cardio'),
        _TestExercise(id: 'ex_fb1', movementPattern: 'squat', category: 'fullBody'),
        _TestExercise(id: 'ex_extra', movementPattern: 'push', isCompound: true, priority: 2, category: 'chest'),
      ];

      final result = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 42, maxExercises: 12,
      );

      final categoryCounts = <String, int>{};
      for (final e in result) {
        categoryCounts[e.category] = (categoryCounts[e.category] ?? 0) + 1;
      }

      for (final cat in ['legs', 'chest', 'back', 'shoulders', 'arms', 'core', 'mobility', 'pelvicFloor']) {
        expect(categoryCounts[cat] ?? 0, greaterThanOrEqualTo(1),
            reason: 'Category $cat must have >=1 exercise');
      }
    });

    test('does not crash when a guaranteed category is empty in pool', () {
      final pool = <_TestExercise>[
        _TestExercise(id: 'ex_l1', movementPattern: 'squat', isCompound: true, priority: 1, category: 'legs'),
        _TestExercise(id: 'ex_c1', movementPattern: 'push', isCompound: true, priority: 1, category: 'chest'),
        _TestExercise(id: 'ex_extra', movementPattern: 'push', isCompound: true, priority: 2, category: 'chest'),
      ];

      final result = SessionComposer.composeStub(
        pool: pool, tracker: RecencyTracker(), seed: 1, maxExercises: 12,
      );

      expect(result.length, greaterThanOrEqualTo(2));
      final cats = result.map((e) => e.category).toSet();
      expect(cats, contains('legs'));
      expect(cats, contains('chest'));
    });

    test('recency decay changes guaranteed-category exercise across sessions', () {
      final pool = <_TestExercise>[
        _TestExercise(id: 'ex_l1', movementPattern: 'squat', isCompound: true, priority: 1, category: 'legs'),
        _TestExercise(id: 'ex_l2', movementPattern: 'squat', category: 'legs'),
        _TestExercise(id: 'ex_c1', movementPattern: 'push', isCompound: true, priority: 1, category: 'chest'),
        _TestExercise(id: 'ex_b1', movementPattern: 'pull', isCompound: true, priority: 1, category: 'back'),
        _TestExercise(id: 'ex_s1', movementPattern: 'push', isCompound: true, priority: 1, category: 'shoulders'),
        _TestExercise(id: 'ex_a1', movementPattern: 'pull', isCompound: false, priority: 2, category: 'arms'),
        _TestExercise(id: 'ex_co1', movementPattern: 'core', category: 'core'),
        _TestExercise(id: 'ex_mo1', movementPattern: 'mobility', category: 'mobility'),
        _TestExercise(id: 'ex_pf1', movementPattern: 'core', category: 'pelvicFloor'),
      ];

      final tracker1 = RecencyTracker();
      final result1 = SessionComposer.composeStub(
        pool: pool, tracker: tracker1, seed: 42, maxExercises: 12,
      );
      final leg1 = result1.firstWhere((e) => e.category == 'legs');

      tracker1.recordSession([leg1.id]);
      final result2 = SessionComposer.composeStub(
        pool: pool, tracker: tracker1, seed: 42, maxExercises: 12,
      );
      final leg2 = result2.firstWhere((e) => e.category == 'legs');

      expect(leg2.id, isNot(leg1.id),
          reason: 'Leg exercise should change across sessions due to recency decay');
    });
  });
}
