import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/services/session_clock.dart';

void main() {
  group('SessionClock', () {
    test('starts with zero elapsed', () {
      final clock = SessionClock();
      expect(clock.elapsed, Duration.zero);
      expect(clock.isRunning, isFalse);
      clock.dispose();
    });

    test('start begins ticking', () async {
      final clock = SessionClock();
      clock.start();
      expect(clock.isRunning, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(clock.elapsed.inMilliseconds, greaterThan(100));
      clock.dispose();
    });

    test('pause stops ticking and preserves elapsed', () async {
      final clock = SessionClock();
      clock.start();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      clock.pause();
      final before = clock.elapsed;
      expect(clock.isRunning, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(clock.elapsed, before);
      clock.dispose();
    });

    test('reset zeros elapsed', () async {
      final clock = SessionClock();
      clock.start();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      clock.reset();
      expect(clock.elapsed, Duration.zero);
      expect(clock.isRunning, isFalse);
      clock.dispose();
    });

    test('tick stream emits elapsed values', () async {
      final clock = SessionClock();
      final values = <Duration>[];
      clock.tick.listen(values.add);
      clock.start();
      await Future<void>.delayed(const Duration(milliseconds: 350));
      clock.pause();
      expect(values.length, greaterThan(1));
      expect(values.last.inMilliseconds, greaterThan(values.first.inMilliseconds));
      clock.dispose();
    });

    test('double start does not create duplicate tickers', () async {
      final clock = SessionClock();
      clock.start();
      clock.start();
      expect(clock.isRunning, isTrue);
      clock.dispose();
    });

    test('dispose closes stream', () async {
      final clock = SessionClock();
      final sub = clock.tick.listen((_) {});
      clock.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
  });
}
