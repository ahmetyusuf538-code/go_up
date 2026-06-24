import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/program_generation/domain/services/recency_tracker.dart';

void main() {
  group('RecencyTracker', () {
    test('returns all false for never-seen exercise', () {
      final tracker = RecencyTracker();
      final r = tracker.getRecency('ex_legs_001');
      expect(r.last1, isFalse);
      expect(r.last3, isFalse);
      expect(r.last7, isFalse);
    });

    test('last1 true for current session', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_legs_001']);
      final r = tracker.getRecency('ex_legs_001');
      expect(r.last1, isTrue);
      expect(r.last3, isTrue);
      expect(r.last7, isTrue);
    });

    test('last1 false, last3 true after 2 sessions', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_legs_001']);
      tracker.recordSession(['ex_chest_001']);
      tracker.recordSession(['ex_back_001']);
      final r = tracker.getRecency('ex_legs_001');
      expect(r.last1, isFalse);
      expect(r.last3, isTrue);
      expect(r.last7, isTrue);
    });

    test('last1/last3 false, last7 true after 5 sessions', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_legs_001']);
      for (var i = 0; i < 4; i++) {
        tracker.recordSession(['ex_other_$i']);
      }
      final r = tracker.getRecency('ex_legs_001');
      expect(r.last1, isFalse);
      expect(r.last3, isFalse);
      expect(r.last7, isTrue);
    });

    test('all false after 8+ session gap', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_legs_001']);
      for (var i = 0; i < 8; i++) {
        tracker.recordSession(['ex_other_$i']);
      }
      final r = tracker.getRecency('ex_legs_001');
      expect(r.last1, isFalse);
      expect(r.last3, isFalse);
      expect(r.last7, isFalse);
    });

    test('expires entries older than 10 sessions', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_legs_001']);
      for (var i = 0; i < 12; i++) {
        tracker.recordSession(['ex_other_$i']);
      }
      final r = tracker.getRecency('ex_legs_001');
      expect(r.last1, isFalse);
      expect(r.last3, isFalse);
      expect(r.last7, isFalse);
      expect(tracker.sessionIndex, 13);
    });

    test('multiple exercises tracked independently', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_a', 'ex_b', 'ex_c']);
      tracker.recordSession(['ex_a']);
      expect(tracker.getRecency('ex_a').last1, isTrue);
      expect(tracker.getRecency('ex_b').last3, isTrue);
      expect(tracker.getRecency('ex_c').last3, isTrue);
    });

    test('sameWeek is true when exercise seen in current week', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_a'], weekIndex: 1);
      final r = tracker.getRecency('ex_a');
      expect(r.sameWeek, isTrue);
    });

    test('sameWeek is false when exercise seen in different week', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_a'], weekIndex: 1);
      tracker.recordSession(['ex_b'], weekIndex: 2);
      final r = tracker.getRecency('ex_a');
      expect(r.sameWeek, isFalse);
    });

    test('recordSession auto-increments weekIndex when not provided', () {
      final tracker = RecencyTracker();
      tracker.recordSession(['ex_a']);
      tracker.recordSession(['ex_b']);
      tracker.recordSession(['ex_c']);
      expect(tracker.weekIndex, 3);
    });
  });
}
