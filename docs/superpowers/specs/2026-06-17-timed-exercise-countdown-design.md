# Time-Based Exercise Countdown Timer

**Status:** Design approved
**Date:** 2026-06-17
**Depends on:** Phase 4 stabilization (99/99 tests passing)

---

## 1. Overview

Add real interactive countdown timer for time-based exercises (plank, wall sit, jumping jacks). Currently these exercises show a static "30 saniye" text with no countdown. This feature adds a circular progress timer with pause/resume, background-aware state management, and difficulty feedback — all without breaking the existing rep-based exercise flow.

### Core Constraints

- Minimal persistence — timer state NOT persisted to disk
- Deterministic behavior — no implicit defaults or timed assumptions
- Backward compatible — rep-based exercises untouched
- Widget lifecycle safe — no zombie timers, no memory leaks

---

## 2. Model Changes

### 2.1 ExerciseType enum

Add to `lib/core/domain/enums.dart`:

```dart
enum ExerciseType { reps, timed }
```

### 2.2 Exercise model update

Add two fields to `Exercise` (freezed, in `lib/features/exercise_library/domain/models/exercise.dart`):

```dart
ExerciseType exerciseType;   // default: ExerciseType.reps
int? durationSeconds;         // non-null only when exerciseType == timed
```

### 2.3 exercises.json update

Add `"exerciseType": "timed"` and `"durationSeconds": <value>` to timed exercises:

| Exercise ID | Duration |
|-------------|----------|
| ex_core_001 (Plank) | 30 |
| ex_core_003 (Side Plank) | 30 |
| To be determined from actual JSON | — |

---

## 3. Background / Kill State Distinction

```
AppLifecycleState.resumed
  → Timer.periodic ticks every 1s, remainingSeconds decreases
  → Circular progress animates

AppLifecycleState.paused (short switch, process alive)
  → Timer.periodic.cancel()
  → remainingSeconds preserved in RAM (local _remainingSeconds variable)
  → On resume: Timer restarts from remainingSeconds

AppLifecycleState.detached / process kill
  → RAM state lost
  → On resume: WorkoutSession.currentExerciseIndex loads
  → Timer starts from durationSeconds (Karar 3: sifirdan baslar)
```

Zero additional persistence.

---

## 4. Timer Widget States

| State | Halka | Merkez | Zorluk Butonları |
|-------|-------|--------|-------------------|
| **Running** | Doluyor, canlı primary renk | Kalan süre (0:18) | Gizli |
| **Paused** | Donmuş, opacity %60 | ▶ play ikonu (büyük) + altında küçük süre | Gizli |
| **Completed** | Tam dolu, yeşil (#1D9E75) | ✓ checkmark + "Tamamlandı!" | Görünür, scale animasyonu (0.9 → 1.0, 300ms) |

Halka üzerinde `progress = elapsed / total` (0.0 → 1.0).

---

## 5. Interaction Flow

```
Egzersiz kartı render edildi
  │
  ├── exerciseType == timed
  │     ├── Timer başlar (Timer.periodic, 1s)
  │     ├── Halka dolmaya başlar
  │     ├── [Kullanıcı tıkladı] → pause
  │     │     ├── Timer.cancel()
  │     │     ├── State: paused
  │     │     └── [Tekrar tıkladı] → resume
  │     │           └── Timer yeniden başlar
  │     ├── [App arka plana geçti]
  │     │     ├── Timer.cancel()
  │     │     └── remainingSeconds RAM'de
  │     ├── [remainingSeconds == 0]
  │     │     ├── HapticFeedback.heavyImpact()
  │     │     ├── State: completed
  │     │     ├── Halka tam dolu + yeşil
  │     │     ├── "Tamamlandı!" + ✓
  │     │     └── Zorluk butonları scale animasyonu ile belirir
  │     └── [Kullanıcı zorluk seçti]
  │           ├── completeExercise() çağrılır (mevcut mekanizma)
  │           ├── _currentExerciseIndex++
  │           └── Sonraki egzersize geç
  │
  └── exerciseType == reps
        └── Mevcut akış — hiçbir değişiklik yok
```

---

## 6. File Structure

### Modified Files

| File | Change |
|------|--------|
| `lib/core/domain/enums.dart` | Add `ExerciseType` enum |
| `lib/features/exercise_library/domain/models/exercise.dart` | Add `exerciseType`, `durationSeconds` fields |
| `assets/exercises.json` | Tag timed exercises with `exerciseType: "timed"` and `durationSeconds` |
| `lib/features/workout/presentation/screens/active_workout_screen.dart` | Add timer widget for timed exercises, pause/resume, background handling |

### New Files

| File | Purpose |
|------|---------|
| `lib/features/workout/presentation/widgets/exercise_timer.dart` | Standalone `ExerciseTimer` widget: circular progress, pause/resume, completed state, lifecycle management |

### Test Files

| File | Tests |
|------|-------|
| `test/features/workout/exercise_timer_test.dart` | Timer states (running, pause, resume, complete), lifecycle (background/foreground), widget dispose |

---

## 7. ExerciseTimer Widget API

```dart
class ExerciseTimer extends StatefulWidget {
  final int durationSeconds;
  final VoidCallback onCompleted;
  final VoidCallback? onPauseChanged; // optional, for analytics

  const ExerciseTimer({
    required this.durationSeconds,
    required this.onCompleted,
    this.onPauseChanged,
  });
}
```

Internal state:
- `_remainingSeconds: int`
- `_isPaused: bool`
- `_isCompleted: bool`
- `_timer: Timer?`
- `_widgetsBindingObserver: WidgetsBindingObserver?`

Lifecycle:
- `initState()` → register `WidgetsBindingObserver`, start timer
- `didChangeAppLifecycleState()` → cancel on paused, restart on resumed (unless already completed)
- `dispose()` → cancel timer, remove observer

---

## 8. Test Cases

1. Timer starts at full duration and counts down
2. Timer reaches 0 → `onCompleted` callback fires
3. Pause stops countdown, resume continues from same point
4. Background/foreground preserves remaining time (paused lifecycle)
5. Completed state shows checkmark, not play icon
6. Widget dispose cancels timer (no zombie ticks)
7. Fast-forward: timer stops at 0, doesn't go negative
