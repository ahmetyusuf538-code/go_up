# Workout Variety Generator — Design Spec

> **Status:** Approved  
> **Date:** 2026-06-24  
> **Goal:** Replace deterministic repetitive workout generation with a variety-first session composition engine that produces 12+ different exercises per session using movement-pattern-based balancing, recency decay, and physiological effort classification.

**Non-goals:** No data changes (exercises.json untouched), no visualization/motor changes, no UI changes in this spec. Pure generator intelligence layer.

---

## Architecture

```
SessionComposer (NEW — replaces ExerciseSelector's scoring logic)
├── exercisePool        (filtered exercises, ~30-100)
├── RecencyTracker       (index-based, exerciseId → lastSeenSessionIndex)
├── patternBalancer      (roundRobin seeding → scoring decision, soft-quota max 2/cycle)
├── EffortClassifier     (physiological load: pattern + compound + priority)
├── setDistributor       (low/medium → 1 set, high → 2 sets)
└── compose(seed, maxExercises: 12) → List<SessionExercise>
```

**Key principle:** `ExerciseSelector` stays — `SessionComposer` runs alongside it. Non-breaking.

---

## 1. Scoring Algorithm

```dart
int score(Exercise e, SessionContext ctx) {
  var s = 0;

  // Pattern diversity (highest weight)
  if (!ctx.usedPatterns.contains(e.movementPattern)) s += 20;

  // Same-pattern consecutive penalty
  s += _consecutiveSamePatternPenalty(e.movementPattern, ctx.consecutivePatternCount);

  // Recency decay
  final recency = ctx.recencyTracker.getRecency(e.id);
  if (recency.last1) s -= 15;
  else if (recency.last3) s -= 8;
  else if (recency.last7) s -= 3;

  // Compound bonus
  if (e.isCompound) s += 3;

  // Deterministic jitter (stable string hash, not platform hashCode)
  s += _seededJitter(ctx.seed, e.id, range: 2);

  return s;
}
```

---

## 2. Selection Flow

```
compose(seed, maxExercises: 12):
  minAcceptable = 8   // soft constraint — pool may be too small
  
  1. Group candidates by movementPattern
  2. Round-robin sort patterns → seeding order
  3. For each cycle:
     a. Score all candidates in current pattern
     b. Pick highest-scored
     c. Enforce soft-quota: max 2 picks per pattern per cycle
     d. Update usedPatterns, consecutiveCount, recencyTracker
  4. Patterns exhausted → re-shuffle, next cycle
  5. Stop when: 12 reached, OR pool exhausted (but ≥8, or max available)
  6. Pool too small → allow repeats with recency penalty only
```

---

## 3. Pattern Fairness

```dart
const _maxPerPatternPerCycle = 2;

int _consecutiveSamePatternPenalty(String pattern, int consecutive) {
  if (consecutive == 1) return -5;
  if (consecutive >= 2) return -15;
  return 0;
}
```

---

## 4. RecencyTracker (Index-Based)

```dart
class RecencyTracker {
  Map<String, int> _lastSeen = {};  // exerciseId → sessionIndex
  int _sessionIndex = 0;

  void recordSession(List<String> exerciseIds) {
    _sessionIndex++;
    for (final id in exerciseIds) {
      _lastSeen[id] = _sessionIndex;
    }
    _lastSeen.removeWhere((_, idx) => _sessionIndex - idx > 10);
  }

  ({bool last1, bool last3, bool last7}) getRecency(String exerciseId) {
    final idx = _lastSeen[exerciseId];
    if (idx == null) return (last1: false, last3: false, last7: false);
    final diff = _sessionIndex - idx;
    return (last1: diff <= 1, last3: diff <= 3, last7: diff <= 7);
  }
}
```

Persistence: `RecencyRepository` wraps `JsonStore` under collection `session_history`. Data preloaded at session start to avoid async lag. Max 10 sessions retained.

---

## 5. Deterministic Jitter (Stable Hash)

```dart
int _seededJitter(int seed, String exerciseId, {int range = 2}) {
  final input = '$seed:$exerciseId';
  final hash = input.codeUnits.fold(0, (h, c) => ((h * 31) + c) & 0x3FFFFFFF);
  return hash % (range * 2 + 1) - range;
}
```

Uses string-based stable hash, not `Object.hashCode` (platform-dependent). Fully reproducible given same seed + exerciseId.

---

## 6. EffortClassifier (Physiological Load)

```dart
enum EffortLevel { low, medium, high }

class EffortClassifier {
  EffortLevel classify(Exercise e) {
    var load = 0;

    load += _patternLoad[e.movementPattern] ?? 2;

    if (e.isCompound) load += 2;
    load += (4 - e.priority);  // priority 1 → +3, priority 3 → +1

    // Mobility/PelvicFloor override → always low
    if (e.category == ExerciseCategory.mobility ||
        e.category == ExerciseCategory.pelvicFloor) {
      load = 1;
    }

    if (load <= 3) return EffortLevel.low;
    if (load <= 5) return EffortLevel.medium;
    return EffortLevel.high;
  }

  static const _patternLoad = {
    MovementPattern.squat: 4,
    MovementPattern.hinge: 4,
    MovementPattern.lunge: 3,
    MovementPattern.push: 3,
    MovementPattern.pull: 3,
    MovementPattern.core: 2,
    MovementPattern.rotation: 2,
    MovementPattern.carry: 1,
    MovementPattern.mobility: 1,
    MovementPattern.staticHold: 3,     // plank, wall-sit etc.
    MovementPattern.antiRotation: 2,   // dead bug, pallof press
  };
}
```

---

## 7. Set Distribution

```dart
int setsFor(EffortLevel level) => switch (level) {
  EffortLevel.low    => 1,
  EffortLevel.medium => 1,
  EffortLevel.high   => 2,
};
// 3+ sets never assigned — user rule
```

---

## 8. Integration with ProgramBuilder

```dart
// OLD: ExerciseSelector follows deterministic score-then-greedy-pick
// NEW: SessionComposer runs alongside for main exercises only

// In ProgramBuilder.build():
final composer = SessionComposer(
  exercises: filteredPool,
  recencyTracker: await RecencyRepository.load(program.id),
  seed: program.id,
);
final session = composer.compose();

// Warmup/cooldown unchanged (5 mobility exercises, dayNumber cycling)
```

`ExerciseSelector` is NOT deleted — only the main-exercise selection path uses `SessionComposer`. This minimizes regression surface.

---

## 9. Variety Impact (Scenario Analysis)

| Profile | Pool size | Before | After |
|---------|-----------|--------|-------|
| Home beginner, FULL_BODY | ~30 | 3-5 same exercises | 12 different |
| Gym advanced, PUSH/PULL/LEGS | ~100 | 5-6 same PUSH | 12 pattern-diverse |
| Home beginner, PUSH day | ~10 | 3-4 push-up variants | 8-10 (pool limit) |
| Gym intermediate, UPPER/LOWER | ~60 | 4-5 repeats | 12 different |

---

## 10. Files

### New
| File | Purpose |
|------|---------|
| `lib/features/program_generation/domain/services/session_composer.dart` | Main composition engine |
| `lib/features/program_generation/domain/services/recency_tracker.dart` | Index-based recency memory |
| `lib/features/program_generation/domain/services/effort_classifier.dart` | Physiological effort model |
| `lib/features/program_generation/data/repositories/recency_repository.dart` | JsonStore persistence for recency |
| `test/features/program_generation/services/session_composer_test.dart` | Composer tests |
| `test/features/program_generation/services/recency_tracker_test.dart` | Recency tests |
| `test/features/program_generation/services/effort_classifier_test.dart` | Effort tests |

### Modified
| File | Change |
|------|--------|
| `lib/features/program_generation/domain/services/program_builder.dart` | Wire SessionComposer for main exercises |

### Untouched
- `exercise_selector.dart` — stays, warmup/cooldown still use it
- `program_exercise.dart` — no model changes
- `exercises.json` — no data changes
- `GoalRules` / `ExperienceRules` — restSeconds unchanged

---

## 11. Success Criteria
- [ ] 12 different exercises per session for FULL_BODY with ≥30 pool
- [ ] Same exercise never repeats within same session
- [ ] Same movement pattern max 2 consecutive picks
- [ ] Recency decay prevents same exercise across 1-3 sessions
- [ ] Deterministic output given same seed + pool + recency state
- [ ] All existing program generation tests still pass
- [ ] `flutter analyze` clean
