import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/services/workout_audio_coordinator.dart';
import 'package:go_up/features/workout/presentation/services/session_clock.dart';

class _FakeAudioPlayer {
  final List<String> sources = [];
  int stopCount = 0;

  Future<void> setSource(AssetSource source) async {}
  Future<void> play(AssetSource source) async { sources.add(source.path); }
  Future<void> stop() async { stopCount++; }
  Future<void> resume() async {}
  Future<void> pause() async {}
  Future<void> seek(Duration position) async {}
  Future<void> dispose() async {}
}

class _FakeNotifier {
  _FakeNotifier({required int remaining}) : _remaining = remaining;
  int _remaining;
  int? get remainingSeconds => _remaining;
}

class _TestableAudioCoordinator extends WorkoutAudioCoordinator {
  _TestableAudioCoordinator(
    SessionClock clock,
    dynamic notifier,
    dynamic tickPlayer,
    dynamic eventPlayer,
  ) : super(clock, notifier, tickPlayer, eventPlayer);
}

void main() {
  group('WorkoutAudioCoordinator', () {
    test('triggers beeps for last 5 seconds, no duplicates', () {
      final clock = SessionClock();
      final notifier = _FakeNotifier(remaining: 5);
      final tickPlayer = _FakeAudioPlayer();
      final eventPlayer = _FakeAudioPlayer();
      final coordinator = _TestableAudioCoordinator(clock, notifier, tickPlayer, eventPlayer);

      coordinator.startListening();
      for (var sec = 5; sec >= 1; sec--) {
        notifier._remaining = sec;
        coordinator.onTick(clock.elapsed);
      }
      coordinator.onTick(clock.elapsed); // same second — debounced

      expect(tickPlayer.sources.length, 5);
      expect(tickPlayer.stopCount, 5);
      coordinator.dispose();
    });

    test('does not beep above 5 seconds', () {
      final clock = SessionClock();
      final notifier = _FakeNotifier(remaining: 10);
      final tickPlayer = _FakeAudioPlayer();
      final eventPlayer = _FakeAudioPlayer();
      final coordinator = _TestableAudioCoordinator(clock, notifier, tickPlayer, eventPlayer);

      coordinator.startListening();
      coordinator.onTick(clock.elapsed);
      expect(tickPlayer.sources, isEmpty);
      coordinator.dispose();
    });
  });
}
