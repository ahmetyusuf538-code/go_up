# Workout UX Upgrade — Design Spec (Timer + Card + Audio)

> **Status:** Approved  
> **Date:** 2026-06-24  
> **Goal:** Transform the workout screen from a list-based state machine with multiple `Timer.periodic` instances into a single-clock, animated, audio-synchronized training experience.

**Core principle:** "UI is a projection of `SessionClock`, not a controller of time."

**Non-goals:** Exercise selection/ProgramBuilder untouched. Visualization motor untouched. Backend/generation unchanged.

---

## Architecture

```
WorkoutScreen
├── WorkoutPhaseNotifier (existing — phase transitions preserved)
├── SessionClock (NEW — single Stopwatch source of time)
│   ├── 100ms tick stream
│   └── elapsed-based remaining-time derivation
├── WorkoutAudioCoordinator (NEW — audioplayers + asset wav)
│   ├── countdown beeps (5-4-3-2-1)
│   ├── phase change sounds (start/finish)
│   └── debounce (no double-beep on same second)
├── WorkoutCardRenderer (UI layer)
│   ├── AnimatedSwitcher (200ms, easeOut/easeIn)
│   ├──   ValueKey('${phase}_${exerciseId ?? 'none'}')
│   └── 3 card types (rep, hold, transition)
└── StreamBuilder<Duration>(clock.tick)
    └── ONLY wraps TimerText + ProgressIndicator
```

---

## 1. SessionClock (Single Source of Time)

**File:** `lib/features/workout/presentation/services/session_clock.dart`

```dart
class SessionClock {
  final Stopwatch _sw = Stopwatch();
  final StreamController<Duration> _tickController = StreamController.broadcast();
  Timer? _ticker;

  Stream<Duration> get tick => _tickController.stream;
  Duration get elapsed => _sw.elapsed;
  bool get isRunning => _sw.isRunning;

  void start() {
    _ticker?.cancel();          // Fix: prevent subscription leak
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

**Key rules:**
- `Timer.periodic` is used ONLY for the 100ms ticker — no other timers exist anywhere.
- All time is derived from `elapsed`, never stored.
- `_ticker?.cancel()` before each `start()` — no subscription leak.
- `pause()` preserves elapsed; `reset()` zeros it.

---

## 2. WorkoutPhaseNotifier Migration (Non-Breaking)

**4 phases, incremental, each phase is independently testable and revertible:**

| Phase | What changes | Risk |
|-------|-------------|------|
| **1: Clock alongside** | `SessionClock` created, started in `ActiveWorkoutScreen`. Tick stream runs but nobody listens. All existing `Timer.periodic` code untouched. | Zero |
| **2: Timing replace** | `_startPreparation`, `_startExerciseTimer`, `_startRest` — replace internal `Timer.periodic` countdown with `clock.tick.listen()`. Derive remaining from `phaseEndTime - clock.elapsed` where `phaseEndTime = clock.elapsed + Duration(seconds: countdownTotal)`. `notifyListeners()` still called on every tick. Public API unchanged. | Low (12 existing notifier tests guard) |
| **3: Cleanup** | Remove old `Timer _timer` field from notifier. Only the `SessionClock` `_ticker` remains. | Low |
| **4: UI animation + audio** | `AnimatedSwitcher` in screen, `StreamBuilder` wrapping countdown widgets, `WorkoutAudioCoordinator` wired. | Medium (UI change) |

**Stream listener lifecycle (Fix #4 — critical):**

```dart
class WorkoutPhaseNotifier {
  StreamSubscription<Duration>? _clockSub;

  void _startListeningToClock() {
    _clockSub?.cancel();  // prevent duplicate listener
    _clockSub = clock.tick.listen((elapsed) {
      final remaining = remainingSeconds;
      if (remaining <= 0) { _clockSub?.cancel(); _onPhaseExpired(); }
      notifyListeners();
    });
  }

  void _stopListeningToClock() {
    _clockSub?.cancel();
    _clockSub = null;
  }
}
```

- Listener starts ONCE per phase. Canceled on phase change or pause. Re-bound on restart.
- `_clockSub?.cancel()` before rebinding — no duplicate listener leak.

**Remaining-time derivation (Fix #3):**

```dart
// In WorkoutPhaseNotifier, when starting a phase:
DateTime? _phaseEndTime;

void _startRest() {
  _phaseEndTime = DateTime.now().add(Duration(seconds: _state.restCountdown));
  // NO Timer.periodic — clock.tick.listen instead
}

// In tick listener:
final remaining = _phaseEndTime != null
    ? _phaseEndTime!.difference(DateTime.now()).inSeconds.clamp(0, 999)
    : 0;
```

This eliminates boundary drift: rest/exercise transitions are precise because remaining is derived from a fixed end-time, not accumulated decrements.

---

## 3. WorkoutAudioCoordinator

**File:** `lib/features/workout/presentation/services/workout_audio_coordinator.dart`

```dart
class WorkoutAudioCoordinator {
  final AudioPlayer _tickPlayer = AudioPlayer();
  final AudioPlayer _eventPlayer = AudioPlayer();
  final SessionClock _clock;
  final WorkoutPhaseNotifier _notifier;
  StreamSubscription<Duration>? _sub;
  int _lastBeepSecond = -1;

  WorkoutAudioCoordinator(this._clock, this._notifier);

  Future<void> init() async {
    await _tickPlayer.setSource(AssetSource('audio/beep_1.wav'));
    await _eventPlayer.setSource(AssetSource('audio/start.wav'));
    // Warm-up: silent play/pause to prime audio pipeline on some devices
    await _tickPlayer.resume();
    await _tickPlayer.pause();
    await _tickPlayer.seek(Duration.zero);
  }

  void startListening() {
    _sub = _clock.tick.listen((elapsed) => _onTick(elapsed));
  }

  void _onTick(Duration elapsed) {
    final remaining = _notifier.remainingSeconds; // derived from phaseEndTime
    if (remaining <= 5 && remaining > 0 && remaining != _lastBeepSecond) {
      _lastBeepSecond = remaining;
      _playBeep();
    }
  }

  Future<void> _playBeep() async {
    await _tickPlayer.stop();
    await _tickPlayer.play(AssetSource('audio/beep_1.wav')); // Fix #1: play() not resume()
  }

  void onPhaseChange(WorkoutPhase phase) async {
    switch (phase) {
      case WorkoutPhase.exercise:
        await _eventPlayer.stop();
        await _eventPlayer.play(AssetSource('audio/start.wav'));
      case WorkoutPhase.completed:
        await _eventPlayer.stop();
        await _eventPlayer.play(AssetSource('audio/finish.wav'));
      default: break;
    }
  }

  void dispose() { _sub?.cancel(); _tickPlayer.dispose(); _eventPlayer.dispose(); }
}
```

**Audio rules:**
- Assets: `assets/audio/beep_1.wav`, `assets/audio/start.wav`, `assets/audio/finish.wav`
- Preloaded at `init()` — zero file IO during workout
- `_lastBeepSecond` debounce — no double-beep on same second
- `play()` with `AssetSource` — not `seek()`/`resume()` (Android race condition fix)
- Silent warm-up play/pause — primes audio pipeline on some devices

**Dependency direction (critical):**

```
SessionClock ──→ WorkoutPhaseNotifier (reads elapsed, derives remaining)
WorkoutPhaseNotifier ──→ WorkoutAudioCoordinator (emits events)
WorkoutAudioCoordinator ──→ SessionClock.tick (reads elapsed, read-only)
```

Audio is read-only on clock state. Notifier is the emitter. No circular dependency.

**`remainingSeconds` purity rule:**

`remainingSeconds` MUST be a pure derived getter, never stored as internal state:

```dart
int get remainingSeconds {
  if (_phaseEndTime == null) return 0;
  return _phaseEndTime!.difference(DateTime.now()).inSeconds.clamp(0, 999);
}
```

Storing `remainingSeconds` as a field reintroduces clock drift — the entire point of SessionClock.

---

## 4. Card System + UI Update Strategy

**WorkoutCardRenderer** replaces the plain `switch(phase)` in `_buildBody()`:

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 200),
  switchInCurve: Curves.easeOut,
  switchOutCurve: Curves.easeIn,
  child: _resolveCard(phase, exercise),
)
```

**3 card types, built on existing widgets:**

| Card | Source | Timer behavior |
|------|--------|----------------|
| **RepExerciseCard** | `_buildExistingExerciseContent` (kept) | `StreamBuilder<Duration>` wrapping `ExerciseTimer` |
| **HoldCard** | Derived from `ExerciseTimer` | Timer-dominant, large font, minimal chrome |
| **TransitionCard** | `CompletedPhase` wrapper | No timer, animated entrance |

**Per-tick rebuild scope (STRICT):**

```
REBUILDS on every tick (100ms):
  ├── TimerText (00:32)              ← StreamBuilder<Duration>
  └── CircularProgressIndicator      ← value update

NEVER rebuilds on tick:
  ├── ExerciseVisualization (skeleton animation)
  ├── Difficulty buttons (Kolaydı/Normaldi/Zordu)
  ├── Instructions text (Yapılış)
  ├── Phase badge (ISINMA/ANA ANTRENMAN)
  └── Exercise name + sets/reps chips
```

**Key pattern:**

```dart
// TimerText — the ONLY widget that subscribes to clock
StreamBuilder<Duration>(
  stream: clock.tick,
  builder: (context, snapshot) {
    final remaining = _notifier.remainingSeconds;
    return Text('$remaining', style: _timerStyle);
  },
)
```

---

## 5. Migration File Map

### New Files
| File | Purpose |
|------|---------|
| `lib/features/workout/presentation/services/session_clock.dart` | Single Stopwatch + 100ms tick stream |
| `lib/features/workout/presentation/services/workout_audio_coordinator.dart` | Audio trigger system |
| `assets/audio/beep_1.wav` | Short countdown tick sound |
| `assets/audio/start.wav` | Exercise start sound |
| `assets/audio/finish.wav` | Workout complete sound |

### Modified Files
| File | Phase | Change |
|------|-------|--------|
| `workout_phase_notifier.dart` | 2-3 | Timer.periodic → remainingSeconds derived from phaseEndTime |
| `active_workout_screen.dart` | 4 | AnimatedSwitcher + StreamBuilder + AudioCoordinator wire-in |
| `pubspec.yaml` | 4 | Add `audioplayers` dependency |

### Untouched
| File | Reason |
|------|--------|
| `skeleton_renderer.dart` | Visualization unchanged |
| `exercise_visualization.dart` | Layout unchanged |
| `rest_phase.dart` / `preparation_phase.dart` | Widgets preserved (StreamBuilder added in screen, not inside them) |
| `session_composer.dart` | Generation untouched |

### Tests
| File | Purpose |
|------|---------|
| `test/features/workout/presentation/services/session_clock_test.dart` | Clock start/pause/reset/tick stream |
| `test/features/workout/presentation/services/workout_audio_coordinator_test.dart` | Beep trigger, debounce, phase sounds |
| Existing `workout_phase_notifier_test.dart` | 12 tests must still pass post-migration |

---

## 6. Success Criteria
- [ ] Single time source — zero `Timer.periodic` outside SessionClock
- [ ] Per-tick rebuild: <5 widgets (only StreamBuilder content)
- [ ] AnimatedSwitcher crossfade on phase change (200ms)
- [ ] Countdown beeps: 5-4-3-2-1, debounced, no double-trigger
- [ ] Audio preloaded — zero IO during workout
- [ ] All 12 existing notifier tests still pass post-migration
- [ ] `flutter analyze` clean
