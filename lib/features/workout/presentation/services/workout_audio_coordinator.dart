import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../models/workout_phase.dart';
import 'session_clock.dart';

class WorkoutAudioCoordinator {
  final dynamic tickPlayer;
  final dynamic eventPlayer;
  final SessionClock clock;
  final dynamic notifier;
  StreamSubscription<Duration>? _sub;
  int _lastBeepSecond = -1;

  WorkoutAudioCoordinator(this.clock, this.notifier,
      [dynamic tickPlayer, dynamic eventPlayer])
      : tickPlayer = tickPlayer ?? AudioPlayer(),
        eventPlayer = eventPlayer ?? AudioPlayer();

  Future<void> init() async {
    await tickPlayer.setSource(AssetSource('audio/beep_1.wav'));
    await eventPlayer.setSource(AssetSource('audio/start.wav'));
    await tickPlayer.resume();
    await tickPlayer.pause();
    await tickPlayer.seek(Duration.zero);
  }

  void startListening() {
    _sub?.cancel();
    _sub = clock.tick.listen((elapsed) => onTick(elapsed));
  }

  @visibleForTesting
  void onTick(Duration elapsed) {
    final remaining = notifier.remainingSeconds ?? 0;
    if (remaining <= 5 && remaining > 0 && remaining != _lastBeepSecond) {
      _lastBeepSecond = remaining;
      _playBeep();
    }
  }

  void _playBeep() {
    tickPlayer.stop();
    tickPlayer.play(AssetSource('audio/beep_1.wav'));
  }

  Future<void> onPhaseChange(WorkoutPhase phase) async {
    switch (phase) {
      case WorkoutPhase.exercise:
        await eventPlayer.stop();
        await eventPlayer.play(AssetSource('audio/start.wav'));
      case WorkoutPhase.completed:
        await eventPlayer.stop();
        await eventPlayer.play(AssetSource('audio/finish.wav'));
      default:
        break;
    }
  }

  void dispose() {
    _sub?.cancel();
    tickPlayer.dispose();
    eventPlayer.dispose();
  }
}
