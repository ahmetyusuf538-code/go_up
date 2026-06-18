# P1 — Workout Persistence & Session Integrity Design

> Scope: persistence, deterministic recovery, correct set tracking, analytics integrity.
> Non-scope: UI redesign, animations, new features, unrelated architecture refactoring.

## 1. Goals

1. A user who closes the app and reopens it resumes exactly where the workout stopped.
2. Set history reflects real set counts and real per-set difficulty, not fabricated bulk logs.
3. Rest duration is driven by `ProgramExercise.restSeconds`, not hardcoded values.
4. Analytics has a single, deterministic, stateless aggregation engine consumed by both Riverpod providers and the statistics screen.

## 2. Resume Persistence

### 2.1 Root cause

`WorkoutSession` already carries resume fields, but `durationSeconds` is only written on `completeWorkout`. The screen saves a snapshot of countdowns, but countdown-based reconstruction drifts because app lifecycle events are not delivered with wall-clock precision.

### 2.2 Design

Persist absolute phase timestamps instead of (or in addition to) raw countdowns:

- `phaseStartedAt: DateTime` — wall-clock start of the currently active phase (local `DateTime.now()`).
- `activePhaseDurationSeconds: int` — planned length of the currently active phase:
  - `preparation` → 5 seconds
  - `exercise` (timed) → `durationSeconds`
  - `exercise` (reps) → 0 (no timer)
  - `rest` → `restSeconds`
  - `completed` / `finished` → 0

On every phase transition, persist:

- `currentExerciseIndex`
- `currentPhase`
- `currentSet`
- `phaseStartedAt`
- `activePhaseDurationSeconds`
- `isPaused`
- `durationSeconds` (accumulated elapsed workout time, excluding paused time)
- `lastSavedAt`

On resume:

1. Compute `elapsedSinceSave = now.difference(lastSavedAt)`.
2. If the session is paused, add 0 to `durationSeconds` and preserve countdowns exactly as saved.
3. If the session is not paused, add `elapsedSinceSave` to `durationSeconds`.
4. Reconstruct remaining time for the active phase deterministically:
   - `remaining = activePhaseDurationSeconds - now.difference(phaseStartedAt).inSeconds`
   - clamp to 0.
5. If the phase has expired, advance to the next deterministic phase.

### 2.3 Paused-session semantics

- Paused phases freeze elapsed timing entirely.
- Paused duration does **not** contribute to `durationSeconds`.
- Paused rest timers resume from the frozen remaining time derived from `phaseStartedAt`.
- A paused session that is backgrounded stays paused; it does not advance phase expiration.

### 2.4 TTL abandonment

- Abandonment logic lives in the repository/domain layer, not the screen.
- `WorkoutSession.isAbandoned(DateTime now, {Duration ttl = const Duration(hours: 24)})` determines whether an incomplete session is too old to resume.
- `WorkoutRepository.getResumableSession()` returns the most recent incomplete, non-abandoned session for a program/day, or `null`.
- The screen asks the repository for a resumable session; it never computes TTL itself.

### 2.5 Backward compatibility

- Old snapshot JSON with only countdown fields is forward-compatible: new absolute-time fields are populated when the next save occurs.
- If `phaseStartedAt` is missing, fall back to the legacy countdown fields and `lastSavedAt`.

## 3. Correct Set Tracking

### 3.1 Root cause

`completeExercise` fabricates `setsCompleted` identical `SetLog` rows with the same timestamp. This breaks set-number progression, set history, and analytics aggregation.

### 3.2 Design

- `WorkoutRepository.completeSet(SetLog)` is the **only** method that writes to `workout_set_logs`.
- `completeExercise` is renamed to `completeExerciseSets` and becomes a thin orchestrator that calls `completeSet` once per set.
- The notifier and screen never fabricate set state.
- `currentSet` displayed by the notifier is derived from repository truth:
  - `currentSet = countOfLoggedSetsForCurrentExercise + 1`.

### 3.3 Synthetic timestamps for rep exercises

Rep exercises without per-set UI log all sets with the **same** `completedAt` timestamp (the moment the user rates difficulty). `setNumber` provides logical ordering: 1, 2, 3, …

This makes the semantics explicit: *we know N sets were completed at this instant, but we do not have intra-exercise timing.* No fake spacing is introduced.

### 3.4 Transaction semantics

`JsonStore` does not support true transactions. The contract for `completeExerciseSets` is:

- Each set log is written independently.
- Partial persistence is acceptable in failure cases: a session may have fewer logged sets than the user performed.
- Callers must tolerate missing sets by recomputing `currentSet` from the logs that actually exist.
- Future work may add a write-ahead event log to enable rollback/replay.

## 4. Dynamic Rest Timing

### 4.1 Root cause

`WorkoutSession.restCountdown` defaults to 30 and some call sites fall back to 30. The notifier already reads `WorkoutExerciseData.restSeconds`, but the source is not consistently plumbed from `ProgramExercise.restSeconds`.

### 4.2 Design

- Remove hardcoded 30s defaults from `WorkoutSession` and `WorkoutState`.
- `ActiveWorkoutScreen` maps `ProgramExercise.restSeconds` into `WorkoutExerciseData`.
- `_restore` uses the current exercise's `restSeconds` when entering rest from a snapshot.
- `_onSetComplete` continues to use `ex.restSeconds`.
- Missing `restSeconds` falls back to a single shared constant (`defaultRestSeconds`), defined in one place.

## 5. Unified Analytics Aggregation Pipeline

### 5.1 Root cause

`StatsCalculator` and `StatisticsServiceImpl` are parallel aggregators producing different models (`ProgressStats` vs `WorkoutStats`). They use different date grouping, streak logic, and set-to-session matching.

### 5.2 Architecture

```
Raw data
  │
  ▼
StatisticsRepositoryImpl ──► WorkoutAnalyticsEngine (pure, deterministic)
                                  │
                                  ▼
                         WorkoutAnalytics (single model)
                                  │
                  ┌───────────────┴───────────────┐
                  ▼                               ▼
       Riverpod providers                 StatisticsScreen
```

### 5.3 New components

- `lib/features/statistics/domain/models/workout_analytics.dart`
  - Single immutable output model containing:
    - `totalWorkouts`, `completedWorkouts`, `completionRate`
    - `currentStreak`, `longestStreak`
    - `totalSets`, `totalDurationSeconds`
    - `difficultyCounts`, `topExercises`
    - `weeklyProgress`, `monthlyHeatmap`, `monthlyComparison`
- `lib/features/statistics/domain/services/workout_analytics_engine.dart`
  - Stateless, pure functions.
  - Internally aggregates from an event stream abstraction.
  - Exposes convenience constructors:
    - `WorkoutAnalyticsEngine.fromSessionsAndLogs(sessions, logs, now)`
    - Future: `WorkoutAnalyticsEngine.fromEvents(events, now)`

### 5.4 Event abstraction

```dart
abstract interface class WorkoutEvent {
  DateTime get occurredAt;
  String get sessionId;
}

class SetCompletedEvent implements WorkoutEvent { ... }
class SessionCompletedEvent implements WorkoutEvent { ... }
```

For now the engine maps `WorkoutSession` + `SetLog` into events internally. A future event-sourced repository can call `fromEvents` without changing consumers.

### 5.5 Analytics contract

| Rule | Definition |
|------|------------|
| **Started workout** | Any `WorkoutSession` row, regardless of `isCompleted`. |
| **Completed workout** | A session where `isCompleted == true`. |
| **Abandoned session** | A started-but-incomplete session whose `lastSavedAt` is older than the abandonment TTL (24 h). Counted as started, not completed. |
| **Workout day** | `DateTime(session.completedAt ?? session.startedAt)` truncated to date. |
| **Streak day** | A calendar day with at least one completed workout. |
| **Current streak** | Consecutive streak days ending today or yesterday. If the most recent workout day is neither today nor yesterday, streak is 0. |
| **Multiple workouts same day** | Count as a single streak day. Volume metrics still sum sets/duration. |
| **Resumed session spanning midnight** | Uses its `startedAt`/`completedAt` for day grouping; streak is driven by completion date. |
| **Partial sessions** | Included in `totalWorkouts` and `completionRate` denominator; excluded from volume metrics. |
| **Orphan set logs** | Ignored unless their `sessionId` matches a known session. |
| **Determinism** | Same `(sessions, logs, now)` triple always yields identical output. |

### 5.6 Consumer changes

- `StatisticsServiceImpl` delegates aggregation to the engine and returns `WorkoutAnalytics`.
- `statistics_notifier.dart` providers return `WorkoutAnalytics`.
- `StatisticsScreen` consumes only the providers; all direct repository reads are removed.

### 5.7 Deprecation

- Delete `StatsCalculator`.
- Delete `ProgressStats`.
- Replace old `WorkoutStats` with `WorkoutAnalytics`.

## 6. Testing Strategy

### 6.1 Resume tests

- Close/reopen at each phase; verify state equality.
- Verify elapsed `durationSeconds` accumulates correctly.
- Verify expired rest timer advances to next set deterministically.
- Verify paused sessions do not advance timers.
- Verify abandoned sessions (>24 h) are not resumed.

### 6.2 Set-tracking tests

- `completeExerciseSets` writes N logs with `setNumber` 1..N.
- Per-session set logs are not leaked to other sessions.
- `currentSet` derives from logged count.

### 6.3 Rest tests

- Rest duration equals `ProgramExercise.restSeconds`.
- Missing `restSeconds` uses the shared default.

### 6.4 Analytics unit tests

- Streak correctness (today, yesterday, gaps).
- Completion rate with completed/partial sessions.
- Multiple workouts same day count as one streak day.
- Resumed/incomplete sessions included in denominator.
- Set aggregation ignores orphan logs.
- Timeline grouping by date.

### 6.5 Golden snapshot tests

- Fixture files under `test/features/statistics/golden/`:
  - `sessions.json`
  - `set_logs.json`
  - `now.json`
  - `expected_analytics.json`
- A single golden test runs the engine against every fixture and compares serialized output.

## 7. Files Affected

### New files

- `lib/features/statistics/domain/models/workout_analytics.dart`
- `lib/features/statistics/domain/services/workout_analytics_engine.dart`
- `test/features/statistics/domain/services/workout_analytics_engine_test.dart`
- `test/features/statistics/golden/sessions.json`
- `test/features/statistics/golden/set_logs.json`
- `test/features/statistics/golden/now.json`
- `test/features/statistics/golden/expected_analytics.json`
- `test/features/statistics/golden/workout_analytics_golden_test.dart`

### Modified files

- `lib/features/workout/domain/models/workout_session.dart`
- `lib/features/workout/domain/models/set_log.dart`
- `lib/features/workout/domain/repositories/workout_repository.dart`
- `lib/features/workout/data/repositories/workout_repository_io.dart`
- `lib/features/workout/presentation/models/workout_phase.dart`
- `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart`
- `lib/features/workout/presentation/screens/active_workout_screen.dart`
- `lib/features/statistics/domain/services/statistics_service.dart`
- `lib/features/statistics/data/services/statistics_service_impl.dart`
- `lib/features/statistics/data/repositories/statistics_repository_io.dart`
- `lib/features/statistics/domain/repositories/statistics_repository.dart`
- `lib/features/statistics/presentation/viewmodels/statistics_notifier.dart`
- `lib/features/statistics/presentation/screens/statistics_screen.dart`

### Deleted files

- `lib/features/statistics/data/stats_calculator.dart`
- `lib/features/statistics/domain/progress_stats.dart`
- `lib/features/statistics/domain/models/workout_stats.dart`

## 8. Risks

- Changing `WorkoutStats`/`ProgressStats` breaks tests and any other UI consumers; all callers are updated in the same PR.
- Moving `StatisticsScreen` to provider-only derived state changes load timing; keep async Future handling inside the screen.
- `completeExerciseSets` with N sequential writes may partially fail on `JsonStore`; the contract accepts partial persistence and derives state from actual logs.
- Existing saved sessions without absolute phase timestamps resume via legacy countdown fallback until the next save.
