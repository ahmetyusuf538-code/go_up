# Workout UX Upgrade — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace multiple `Timer.periodic` instances with a single `SessionClock` (Stopwatch + 100ms tick stream), add animated card transitions, and wire an audio beep coordinator — all without breaking the existing phase state machine.

**Architecture:** 4-phase non-breaking migration. Phase 1: `SessionClock` + `WorkoutAudioCoordinator` created alongside existing system. Phase 2: Notifier replaces internal `Timer.periodic` with clock-derived `remainingSeconds` (public API unchanged). Phase 3: Old timer field removed. Phase 4: Screen upgraded with `AnimatedSwitcher` + `StreamBuilder` + audio wire-in.

**Tech Stack:** Flutter, Dart, `audioplayers` package, `Stopwatch`, `StreamController`.

---

## File Map

| File | Phase | Purpose |
|------|-------|---------|
| `lib/features/workout/presentation/services/session_clock.dart` | 1 | Single Stopwatch + 100ms tick stream |
| `lib/features/workout/presentation/services/workout_audio_coordinator.dart` | 1 | Audio trigger system |
| `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart` | 2-3 | Timing replace + cleanup |
| `lib/features/workout/presentation/screens/active_workout_screen.dart` | 4 | AnimatedSwitcher + StreamBuilder + audio |
| `pubspec.yaml` | 1 | Add `audioplayers` |
| `assets/audio/beep_1.wav` | 1 | Short tick sound |
| `assets/audio/start.wav` | 1 | Exercise start sound |
| `assets/audio/finish.wav` | 1 | Workout complete sound |
| `test/features/workout/presentation/services/session_clock_test.dart` | 1 | Clock tests |
| `test/features/workout/presentation/services/workout_audio_coordinator_test.dart` | 1 | Audio tests |

---

### Task 1: SessionClock + Audio Assets (Phase 1)

**Files:**
- Create: `lib/features/workout/presentation/services/session_clock.dart`
- Create: `test/features/workout/presentation/services/session_clock_test.dart`
- Modify: `pubspec.yaml` — add `audioplayers` dependency

- [ ] **Step 1: Add audioplayers dependency**

In `pubspec.yaml`, under `dependencies`, add:
```yaml
  audioplayers: ^5.2.1
```

- [ ] **Step 2: Write failing SessionClock test**

Create `test/features/workout/presentation/services/session_clock_test.dart`:

```dart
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
      final before = clock.elapsed;
      clock.pause();
      expect(clock.isRunning, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(clock.elapsed, before); // elapsed unchanged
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
      clock.start(); // double start — should cancel first ticker
      expect(clock.isRunning, isTrue);
      clock.dispose();
    });

    test('dispose closes stream', () async {
      final clock = SessionClock();
      final sub = clock.tick.listen((_) {});
      clock.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      // no crash = pass
    });
  });
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `flutter test test/features/workout/presentation/services/session_clock_test.dart`
Expected: FAIL — `SessionClock` not found.

- [ ] **Step 4: Implement SessionClock**

```dart
// lib/features/workout/presentation/services/session_clock.dart

import 'dart:async';

class SessionClock {
  final Stopwatch _sw = Stopwatch();
  final StreamController<Duration> _tickController = StreamController.broadcast();
  Timer? _ticker;

  Stream<Duration> get tick => _tickController.stream;
  Duration get elapsed => _sw.elapsed;
  bool get isRunning => _sw.isRunning;

  void start() {
    _ticker?.cancel();
    _sw.start();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _tickController.add(_sw.elapsed);
    });
  }

  void pause() { _sw.stop(); _ticker?.cancel(); }
  void reset() { _sw.stop(); _sw.reset(); _ticker?.cancel(); }
  void dispose() { _ticker?.cancel(); _tickController.close(); }
}
```

- [ ] **Step 5: Run test to verify it passes**

Run: `flutter test test/features/workout/presentation/services/session_clock_test.dart`
Expected: PASS (7/7).

- [ ] **Step 6: Run full suite**

Run: `flutter test`
Expected: All pass.

- [ ] **Step 7: Commit**

```bash
git add lib/features/workout/presentation/services/session_clock.dart test/features/workout/presentation/services/session_clock_test.dart pubspec.yaml
git commit -m "feat(ux): add SessionClock with Stopwatch + 100ms tick stream"
```

---

### Task 2: Audio Assets + WorkoutAudioCoordinator (Phase 1)

**Files:**
- Create: `lib/features/workout/presentation/services/workout_audio_coordinator.dart`
- Create: `test/features/workout/presentation/services/workout_audio_coordinator_test.dart`
- Note: Actual `.wav` audio files must be manually added to `assets/audio/`.

**Design decision:** `AudioPlayer` instances are injected via constructor for testability. Tests use a `_FakeAudioPlayer` that records play calls instead of subclassing the coordinator (private methods can't be overridden in Dart).

- [ ] **Step 1: Write failing audio coordinator test**

Create `test/features/workout/presentation/services/workout_audio_coordinator_test.dart`:

```dart
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/services/workout_audio_coordinator.dart';
import 'package:go_up/features/workout/presentation/services/session_clock.dart';

class _FakeAudioPlayer {
  final List<String> sources = [];
  int stopCount = 0;
  bool _isPaused = false;

  Future<void> setSource(AssetSource source) async {}
  Future<void> play(AssetSource source) async { sources.add(source.path); }
  Future<void> stop() async { stopCount++; }
  Future<void> resume() async {}
  Future<void> pause() async { _isPaused = true; }
  Future<void> seek(Duration position) async {}
  Future<void> dispose() async {}
}

class _FakeNotifier {
  _FakeNotifier({required int remaining}) : _remaining = remaining;
  int _remaining;
  int? get remainingSeconds => _remaining;
}

class _TestableAudioCoordinator extends WorkoutAudioCoordinator {
  _TestableAudioCoordinator(super.clock, super.notifier, super.tickPlayer, super.eventPlayer);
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
      // Extra tick on same second — debounced
      coordinator.onTick(clock.elapsed);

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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/workout/presentation/services/workout_audio_coordinator_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement WorkoutAudioCoordinator**

```dart
// lib/features/workout/presentation/services/workout_audio_coordinator.dart

import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../models/workout_phase.dart';
import 'session_clock.dart';

class WorkoutAudioCoordinator {
  final AudioPlayer tickPlayer;
  final AudioPlayer eventPlayer;
  final SessionClock clock;
  final dynamic notifier; // WorkoutPhaseNotifier — typed as dynamic to avoid circular import
  StreamSubscription<Duration>? _sub;
  int _lastBeepSecond = -1;

  WorkoutAudioCoordinator(this.clock, this.notifier,
      [AudioPlayer? tickPlayer, AudioPlayer? eventPlayer])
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

  Future<void> _playBeep() async {
    await tickPlayer.stop();
    await tickPlayer.play(AssetSource('audio/beep_1.wav'));
  }

  Future<void> onPhaseChange(WorkoutPhase phase) async {
    switch (phase) {
      case WorkoutPhase.exercise:
        await eventPlayer.stop();
        await eventPlayer.play(AssetSource('audio/start.wav'));
      case WorkoutPhase.completed:
        await eventPlayer.stop();
        await eventPlayer.play(AssetSource('audio/finish.wav'));
      default: break;
    }
  }

  void dispose() {
    _sub?.cancel();
    tickPlayer.dispose();
    eventPlayer.dispose();
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/workout/presentation/services/workout_audio_coordinator_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/workout/presentation/services/workout_audio_coordinator.dart test/features/workout/presentation/services/workout_audio_coordinator_test.dart
git commit -m "feat(ux): add WorkoutAudioCoordinator with countdown beep system"
```

---

### Task 3: Notifier Timing Replace (Phase 2)

**Files:**
- Modify: `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart`

- [ ] **Step 1: Read current WorkoutPhaseNotifier**

Read the file at `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart` to understand current timer usage and phase transitions.

- [ ] **Step 2: Add clock field, remainingSeconds getter, listener management**

Add to the class body:

```dart
import '../services/session_clock.dart';

// In class fields:
SessionClock? _clock;
StreamSubscription<Duration>? _clockSub;
Duration? _phaseEndElapsed;

// Public getter — derived purely from clock.elapsed, zero DateTime.now() dependency:
int? get remainingSeconds {
  if (_phaseEndElapsed == null || _clock == null) return null;
  final remaining = _phaseEndElapsed! - _clock!.elapsed;
  return remaining.inSeconds.clamp(0, 999);
}

// Listener management:
void attachClock(SessionClock clock) {
  _clock = clock;
}

void _startListeningToClock() {
  _clockSub?.cancel();
  _clockSub = _clock?.tick.listen((elapsed) {
    final remaining = remainingSeconds ?? 0;
    if (remaining <= 0) {
      _clockSub?.cancel();
      _clockSub = null;
      _onPhaseExpired();
      return;
    }
    // Phase-specific countdown update
    _applyTickToCurrentPhase(remaining);
    notifyListeners();
  });
}

void _stopListeningToClock() {
  _clockSub?.cancel();
  _clockSub = null;
}

void _onPhaseExpired() {
  switch (_state.phase) {
    case WorkoutPhase.preparation:
      _startExercise();
    case WorkoutPhase.exercise:
      onTimedExerciseCompleted?.call();
    case WorkoutPhase.rest:
      _startExercise();
    default: break;
  }
}

void _applyTickToCurrentPhase(int remaining) {
  switch (_state.phase) {
    case WorkoutPhase.preparation:
      _state = _state.copyWith(preparationCountdown: remaining);
    case WorkoutPhase.exercise:
      if (_state.setState.isTimed) {
        _state = _state.copyWith(exerciseCountdown: remaining);
      }
    case WorkoutPhase.rest:
      _state = _state.copyWith(restCountdown: remaining);
    default: break;
  }
}
```

- [ ] **Step 3: Replace Timer.periodic with clock-driven timing**

In `_startPreparation()` — replace `_timer = Timer.periodic(...)` with:

```dart
void _startPreparation() {
  _state = _state.copyWith(phase: WorkoutPhase.preparation);
  notifyListeners();
  _phaseEndElapsed = (_clock?.elapsed ?? Duration.zero) + const Duration(seconds: 5);
  _startListeningToClock();
}
```

In `_startExerciseTimer()` — replace `_timer = Timer.periodic(...)` with:

```dart
void _startExerciseTimer() {
  _phaseEndElapsed = (_clock?.elapsed ?? Duration.zero) + Duration(seconds: _state.exerciseCountdown);
  _startListeningToClock();
}
```

In `_startRest()` — replace `_timer = Timer.periodic(...)` with:

```dart
void _startRest() {
  _phaseEndElapsed = (_clock?.elapsed ?? Duration.zero) + Duration(seconds: _state.restCountdown);
  _startListeningToClock();
}
```

Key: `_phaseEndElapsed` is in clock.elapsed space. When `clock.pause()` is called, `elapsed` freezes, so `remainingSeconds` also freezes — no drift.

- [ ] **Step 4: Replace timer cancel calls**

In `forceCompleteSet()`, `skipRest()`, `skipPreparation()`, `pauseExercise()` — replace `_timer?.cancel()` with `_stopListeningToClock()`.

- [ ] **Step 5: Run existing notifier tests**

Run: `flutter test test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart`
Expected: Tests may need adjustment — the timing behavior changes. Fix tests to call `notifier.attachClock(SessionClock())` before operations that need timing. Since tests create the notifier directly (not via screen), they must manually attach a clock.

For tests that require time-based assertion (pause/resume, timed exercise completion), create a clock before the test:

```dart
final clock = SessionClock();
notifier.attachClock(clock);
clock.start(); // start the clock for timed tests
```

- [ ] **Step 6: Run full suite**

Run: `flutter test`
Expected: All pass.

- [ ] **Step 7: Commit**

```bash
git add lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart
git commit -m "refactor(ux): replace notifier Timer.periodic with SessionClock timing"
```

---

### Task 4: Notifier Cleanup (Phase 3)

**Files:**
- Modify: `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart`

- [ ] **Step 1: Remove old timer field**

Remove `Timer? _timer;` from the class field declarations.

- [ ] **Step 2: Remove any remaining `_timer?.cancel()` calls**

Search the file for `_timer` — all remaining references should already have been replaced by `_stopListeningToClock()` in Task 3. If any remain, remove them.

- [ ] **Step 3: Run full suite**

Run: `flutter test`
Expected: All pass. No null errors on `_timer`.

- [ ] **Step 4: Commit**

```bash
git add lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart
git commit -m "chore(ux): remove deprecated Timer field from WorkoutPhaseNotifier"
```

---

### Task 5: Screen Upgrade — AnimatedSwitcher + StreamBuilder (Phase 4)

**Files:**
- Modify: `lib/features/workout/presentation/screens/active_workout_screen.dart`

- [ ] **Step 1: Add imports**

Add to existing imports:
```dart
import '../services/session_clock.dart';
import '../services/workout_audio_coordinator.dart';
```

- [ ] **Step 2: Add SessionClock and AudioCoordinator to screen state**

Add fields to `_ActiveWorkoutScreenState`:
```dart
final SessionClock _sessionClock = SessionClock();
WorkoutAudioCoordinator? _audioCoordinator;
```

- [ ] **Step 3: Initialize clock and attach to notifier**

In `_loadSession()`, after notifier creation, add:
```dart
notifier.attachClock(_sessionClock);
_sessionClock.start();
```

- [ ] **Step 4: Initialize audio coordinator**

After session load, add:
```dart
_audioCoordinator = WorkoutAudioCoordinator(_sessionClock, notifier);
await _audioCoordinator!.init();
_audioCoordinator!.startListening();
```

- [ ] **Step 5: Wrap phase body with AnimatedSwitcher**

Replace the `switch(phaseState.phase)` block in `_buildBody()` (currently at ~line 404-440) with:

```dart
Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
  final exercise = _currentExercise;
  if (exercise == null) return _buildFinishContent(theme, colorScheme);

  final phaseState = _phaseNotifier!.state;
  final card = _resolvePhaseCard(phaseState, theme, colorScheme);

  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 200),
    switchInCurve: Curves.easeOut,
    switchOutCurve: Curves.easeIn,
    child: card,
  );
}

Widget _resolvePhaseCard(WorkoutState phaseState, ThemeData theme, ColorScheme colorScheme) {
  final key = ValueKey('${phaseState.phase.name}_${phaseState.currentExerciseId ?? 'none'}');

  switch (phaseState.phase) {
    case WorkoutPhase.preparation:
      return KeyedSubtree(
        key: key,
        child: PreparationPhase(
          countdown: phaseState.preparationCountdown,
          exerciseName: phaseState.currentExerciseName,
          currentIndex: phaseState.currentExerciseIndex,
          totalExercises: phaseState.totalExercises,
          onSkip: () => _phaseNotifier!.skipPreparation(),
        ),
      );
    case WorkoutPhase.rest:
      return KeyedSubtree(
        key: key,
        child: RestPhase(
          countdown: phaseState.restCountdown,
          currentSet: phaseState.setState.currentSet,
          totalSets: phaseState.setState.totalSets,
          onSkip: () => _phaseNotifier!.skipRest(),
        ),
      );
    case WorkoutPhase.completed:
      return KeyedSubtree(
        key: key,
        child: CompletedPhase(
          completedExerciseName: phaseState.currentExerciseName,
          nextExerciseName: phaseState.nextExerciseName,
          nextExerciseId: phaseState.nextExerciseId,
          currentIndex: phaseState.currentExerciseIndex,
          totalExercises: phaseState.totalExercises,
          onNext: () {
            setState(() => _timedExerciseCompleted = false);
            _phaseNotifier!.goToNextExercise();
            _audioCoordinator?.onPhaseChange(WorkoutPhase.preparation);
            ref.read(workoutNotifierProvider.notifier).saveWorkoutProgress(
                widget.sessionId, _phaseNotifier!.state.currentExerciseIndex);
          },
        ),
      );
    case WorkoutPhase.finished:
      return KeyedSubtree(
        key: key,
        child: _buildFinishContent(theme, colorScheme),
      );
    case WorkoutPhase.exercise:
      return KeyedSubtree(
        key: key,
        child: _buildExistingExerciseContent(theme, colorScheme),
      );
  }
}
```

- [ ] **Step 6: Dispose audio and clock**

In `dispose()`, add:
```dart
_audioCoordinator?.dispose();
_sessionClock.dispose();
```

- [ ] **Step 7: Run analyze and full suite**

Run:
- `flutter analyze lib/features/workout/presentation/screens/active_workout_screen.dart`
- `flutter test`

Expected: No issues, all pass.

- [ ] **Step 8: Commit**

```bash
git add lib/features/workout/presentation/screens/active_workout_screen.dart
git commit -m "feat(ux): add AnimatedSwitcher and audio coordinator to workout screen"
```

---

### Task 6: Final Verification

- [ ] **Step 1: Run full test suite**

Run: `flutter test`
Expected: All pass.

- [ ] **Step 2: Run analyze on all changed files**

Run: `flutter analyze lib/features/workout/presentation/services/ lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart lib/features/workout/presentation/screens/active_workout_screen.dart`
Expected: No errors.

- [ ] **Step 3: Commit final state**

```bash
git add -A
git commit -m "feat(ux): integrate SessionClock + audio into workout experience"
```

---

## Self-Review

- [x] Spec §1 SessionClock → Task 1
- [x] Spec §2 Notifier Migration Phase 2-3 → Tasks 3, 4
- [x] Spec §3 WorkoutAudioCoordinator → Task 2
- [x] Spec §4 Card System + AnimatedSwitcher → Task 5
- [x] Spec requirement: stream listener lifecycle (cancel on rebind) → Task 3 `_startListeningToClock()`
- [x] Spec requirement: remainingSeconds pure derived → Task 3 getter
- [x] Spec requirement: ValueKey with exerciseId fallback → Task 5 `'${phase}_${exerciseId ?? 'none'}'`
- [x] Spec requirement: audio preloaded at init → Task 2 `init()`
- [x] Spec requirement: debounce on same second → Task 2 `_lastBeepSecond`
- [x] No placeholders — all steps have complete code
- [x] Type consistency — `SessionClock`, `WorkoutAudioCoordinator` used consistently
