# Phase 3c: Unified Deterministic Coaching Engine (+ Phase 4 Stabilization)

**Status:** Phase 3c spec-locked, Phase 4 implemented
**Date:** 2026-06-17
**Depends on:** Phase 3b (replacement system validated, 51/51 tests passing)

---

## 1. Overview

Replace the current scattered coaching intelligence (`ProgramIntelligence` with embedded `_checkAdvancement`, `_checkDeload`, `findReplacements`) with a unified deterministic coaching engine built on seven isolated evaluators, a centralized aggregator, and a thin orchestration layer.

### Core Philosophy

| Constraint | Meaning |
|---|---|
| Deterministic | No randomness in ordering, scoring, or selection |
| Stateless evaluators | Pure functions of `CoachingContext` only |
| Minimal persistence | Only `ProgramMemory` for cooldowns/dismissals |
| Recommendation-first UX | Engine produces recommendations; UI owns acceptance |
| Low-friction | Max 3 recommendations per evaluation |
| Explainable | Every recommendation has a clear trigger condition |

---

## 2. File Structure

```
lib/features/program_generation/domain/services/coaching/
├── models/
│   ├── coaching_context.dart          (NEW)
│   ├── recommendation_cooldown.dart   (NEW)
│   ├── recommendation_priority.dart   (NEW)
│   ├── recommendation_type.dart       (NEW — enum, replaces string constants)
│   └── evaluation_result.dart         (NEW — wrapper)
├── engine/
│   ├── signal_evaluator.dart          (NEW — abstract contract)
│   ├── coaching_engine.dart           (NEW — thin orchestrator)
│   ├── recommendation_aggregator.dart (NEW — dedup/cooldown/sort/cap)
│   └── evaluators/
│       ├── behavioral/
│       │   ├── inactivity_evaluator.dart  (NEW)
│       │   └── consistency_evaluator.dart (NEW)
│       └── performance/
│           ├── progression_evaluator.dart (REFACTOR from _checkAdvancement)
│           ├── recovery_evaluator.dart    (REFACTOR from _checkDeload)
│           ├── replacement_evaluator.dart (REFACTOR from findReplacements)
│           ├── plateau_evaluator.dart     (NEW)
│           └── variety_evaluator.dart     (NEW)
├── coaching_recommendation.dart       (updated — use RecommendationType enum)
├── program_memory.dart                (updated — add List<RecommendationCooldown>)
└── program_intelligence.dart          (DEPRECATED — thin wrapper)
```

---

## 3. Models

### 3.1 RecommendationType (enum)

```dart
enum RecommendationType {
  inactivity,
  recovery,
  plateau,
  progression,
  replacement,
  consistency,
  variety,
}
```

Replaces `CoachingRecommendation.typeLevelUp` etc. string constants. Backward compat: keep old constants as deprecated aliases during migration.

### 3.2 RecommendationPriority (enum)

```dart
enum RecommendationPriority {
  critical, // inactivity 30d
  high,     // inactivity 14d, recovery
  medium,   // inactivity 7d, plateau, progression, replacement
  low,      // consistency, variety
}
```

### 3.3 CoachingContext (immutable, precomputed)

```dart
class CoachingContext {
  // Input state
  final UserProfile profile;
  final Program? activeProgram;
  final List<WorkoutSession> sessions;
  final ProgramMemory memory;
  final DateTime now;
  final Map<String, ExerciseAdaptation> adaptations;

  // Precomputed derived metrics (computed once before evaluators)
  final double completionRate;
  final int totalPlannedWorkouts;
  final int totalCompletedWorkouts;
  final double hardRatio;
  final int inactivityDays;
  final Set<String> recentExerciseIds;
  final double lastCompletionRate;
  final double secondLastCompletionRate;
  final int completedPrograms;
  final int totalAdaptationEvents;

  // Precomputed trend helpers (widely shared signals only)
  final bool isCompletionTrendingDown;
  final bool isHighFatigue;
  final bool isInactive;
  final bool levelUpEligible;
}
```

Rules:
- Immutable, data-only, dependency-free
- Does NOT contain `availableExercises` (catalog data)
- `levelUpEligible` is derived from context signals, NOT from ProgressionEvaluator output
- Trend helpers are only widely-shared signals — do not bloat

### 3.4 RecommendationCooldown (typed model)

```dart
class RecommendationCooldown {
  final RecommendationType type;
  final String? targetId;
  final DateTime expiresAt;
}
```

Stored as `List<RecommendationCooldown>` in `ProgramMemory`. NOT a generic `Map<String, DateTime>`.

### 3.5 EvaluationResult (wrapper)

```dart
class EvaluationResult {
  final List<CoachingRecommendation> recommendations;
}
```

Future-proof for suppressed recommendations, debug traces, signal snapshots.

### 3.6 ProgramMemory (updated)

```dart
class ProgramMemory {
  final DateTime? lastCompletedAt;
  final Map<String, String> replacementPreferences;
  final List<String> dismissedReplacementExerciseIds;
  final List<RecommendationCooldown> cooldowns;  // NEW

  // Existing methods preserved
  ProgramMemory withCooldown(RecommendationCooldown c) { ... }
  // Cooldown cleanup owned by Aggregator, NOT ProgramMemory
}
```

`ProgramMemory` remains passive immutable state. No `expireCooldowns()` method — expiration cleanup is the Aggregator's responsibility.

---

## 4. Architecture

### 4.1 Layers

```
CoachingEngine (thin orchestration)
  │
  ├── Evaluators (7x, executed in fixed priority order)
  │     └── each returns List<CoachingRecommendation>
  │     └── isolated, no cross-evaluator awareness
  │     └── ReplacementEvaluator receives ExerciseCatalog via constructor
  │     └── PlateauEvaluator gates on totalAdaptationEvents >= 6
  │
  └── RecommendationAggregator
        ├── dedup: same type + same targetId → keep higher priority
        ├── cooldown: skip if matching cooldown exists and not expired
        ├── sort: priority enum ordinal → type enum ordinal → targetId
        └── cap: max 3
```

### 4.2 SignalEvaluator Contract

```dart
abstract class SignalEvaluator {
  List<CoachingRecommendation> evaluate(CoachingContext context);
}
```

- No `evaluatorId` — `RecommendationType` + `targetId` suffice
- Stateless, pure, side-effect free
- No knowledge of other evaluators
- No repository/catalog access (except ReplacementEvaluator constructor)

### 4.3 CoachingEngine

```dart
class CoachingEngine {
  final List<SignalEvaluator> _evaluators;
  final RecommendationAggregator _aggregator;

  EvaluationResult evaluate(CoachingContext context) {
    // 1. Execute all evaluators in priority order
    // 2. Collect all recommendations
    // 3. Pass to Aggregator
    // 4. Return EvaluationResult
  }
}
```

### 4.4 RecommendationAggregator

Responsibilities:
1. **Deduplication**: same `RecommendationType` + same `targetId` → keep highest priority only
2. **Cooldown filtering**: skip recommendations with unexpired matching cooldowns
3. **Cooldown cleanup**: remove expired cooldowns from the persisted list
4. **Sorting**: `priority` enum ordinal → `type` enum ordinal → `targetId` (deterministic tiebreak)
5. **Capping**: max 3 recommendations total

---

## 5. Evaluator Specifications

### 5.1 Behavioral Evaluators

#### InactivitySignalEvaluator
| Tier | Trigger | Recommendation | Priority |
|------|---------|----------------|----------|
| Soft (7d) | No completed workout in 7 days | Gentle restart encouragement | medium |
| Strong (14d) | No completed workout in 14 days | Suggest lighter restart / deload | high |
| Very strong (30d) | No completed workout in 30 days | Suggest fresh regenerated program | critical |

- Uses completed workout timestamps only (not app opens)
- Escalation is tiered: higher tier recommendation replaces lower one

#### ConsistencySignalEvaluator
| Trigger | Recommendation | Priority |
|---------|----------------|----------|
| `completionRate < 60%` AND `totalPlannedWorkouts >= 4` AND (`last 2 planned missed` OR `inactivityDays >= 5`) | Soft adherence nudge | low |

- No aggressive "guilt coaching" — soft encouragement only
- Does NOT trigger if inactivity evaluator already fired (dedup)

### 5.2 Performance Evaluators

#### ProgressionSignalEvaluator
| Trigger | Recommendation | Priority |
|---------|----------------|----------|
| Beginner: `completedPrograms >= 3` AND `avgCompletionRate >= 80%` | Level up to intermediate | medium |
| Intermediate: `completedPrograms >= 5` AND `avgCompletionRate >= 80%` | Level up to advanced | medium |

#### RecoverySignalEvaluator
| Trigger | Recommendation | Priority |
|---------|----------------|----------|
| `adaptations >= 4` AND (`hardRatio > 40%` AND `lastCompletionRate < 70%`) OR (`persistentHardRatio > 30%`) | Deload / recovery week | high |

`persistentHardRatio`: ratio of exercises with `weightedDifficulty > 0.5` AND `totalUseCount >= 3`.

#### ReplacementSignalEvaluator
| Trigger | Recommendation | Priority |
|---------|----------------|----------|
| Non-core: `weightedDifficulty > 0.5` AND `totalUseCount >= 2` | Suggest alternative exercise | medium |
| Core compound: `weightedDifficulty > 0.75` AND `totalUseCount >= 3` | Suggest alternative exercise | medium |

- Receives `ExerciseCatalog` via constructor (NOT from CoachingContext)
- Single replacement per evaluation
- Respects `dismissedReplacementExerciseIds`
- Respects pending `replacementPreferences`
- Diversity bonus for candidates not in `recentExerciseIds`

#### PlateauSignalEvaluator
| Trigger | Recommendation | Priority |
|---------|----------------|----------|
| `completionRate >= 80%` AND `completedPrograms >= 2` AND `totalAdaptationEvents >= 6` AND `hardRatio > 0.3` AND NOT `levelUpEligible` | Introduce variation / suggest deload / review progression | medium |

- `totalAdaptationEvents >= 6` guard prevents beginner false-triggers
- `levelUpEligible` from context (NOT from ProgressionEvaluator) — no cross-evaluator coupling
- Perception/adaptation based only (no bodyweight/load tracking)

#### VarietySignalEvaluator
| Trigger | Recommendation | Priority |
|---------|----------------|----------|
| Same exercise across >= 3 consecutive completed programs | Suggest movement variation | low |
| Same movementPattern > 70% of muscle group selection history | Suggest pattern diversity | low |

- Generates coaching recommendations only — does NOT directly replace exercises
- Replacement evaluator owns actual replacement suggestions

---

## 6. Global Rules

| Rule | Value |
|---|---|
| Max recommendations per evaluation | 3 |
| Priority sort order | inactivity → recovery → plateau → progression → replacement → consistency → variety |
| Deduplication | Same `type` + same `targetId` → keep highest priority |
| Secondary sort tiebreak | `priority` ordinal → `type` ordinal → `targetId` |
| Cooldown (non-inactivity) | Same type: min 1 program cycle |
| Cooldown (inactivity) | 7-day minimum between inactivity nudges |
| Determinism | No randomization in evaluator ordering, scoring, or tiebreaking |

---

## 7. Migration Strategy

1. **Do NOT delete `ProgramIntelligence`.** Convert to thin wrapper:
   ```dart
   class ProgramIntelligence {
     ProgramIntelligence._();
     static List<CoachingRecommendation> evaluate({...}) {
       // Convert params to CoachingContext
       // Delegate to CoachingEngine
     }
   }
   ```
2. Existing callers (`program_notifier.dart`, tests) continue working.
3. `program_notifier.dart` migrates to `CoachingEngine` directly later.
4. Remove deprecated wrapper once all callsites migrated.

---

## 8. Implementation Constraints

- Evaluators MUST be pure, stateless, deterministic, side-effect free
- No evaluator calls any repository (except `ReplacementEvaluator` via constructor `ExerciseCatalog`)
- No evaluator inspects another evaluator's results
- No randomization anywhere in the pipeline
- `ProgramMemory` remains passive immutable — no mutation helpers for cooldown cleanup
- Aggregator owns cooldown expiration cleanup responsibility
- `CoachingContext` is precomputed once before evaluator execution

---

## 9. Testing Strategy

| Layer | Test Type |
|-------|-----------|
| Each evaluator | Unit: given CoachingContext → expected recommendations |
| Aggregator | Unit: dedup, cooldown filtering, sort, cap |
| CoachingEngine | Integration: full pipeline with all evaluators |
| ProgramIntelligence wrapper | Regression: same inputs → same outputs as pre-refactor |
| Determinism | Snapshot: identical context → identical result every time |

---

## 10. Future Expansion (NOT in scope)

- Recommendation history analytics
- Real-time calibration from production usage data

---

## Phase 4: Stabilization & Calibration

**Status:** Implemented — 2026-06-17
**Commit:** `5b80073`

### 4.1 — Determinism Validation Layer

8 golden snapshot tests ensure the engine produces identical output for identical input across:
- Empty context, single-trigger, multi-trigger
- Cooldown suppression, dedup consistency
- Max-cap truncation, plateau/recovery collision
- Replacement pending-preferences suppression

### 4.2 — Recommendation Diagnostics

- `SuppressedRecommendation` model: `(type, targetId, id, reason)` — tracks `cooldown`/`duplicate`/`cap` suppressions
- `EvaluationTrace` model: `(evaluatorId, produced, suppressed)` — per-evaluator diagnostic metrics
- `EvaluationResult` expanded with `suppressed` and `traces` fields (backward-compatible defaults)
- Aggregator `aggregateWithDiagnostics()` populates all suppression reasons and per-type counts

### 4.3–4.7 — Calibration Guidelines (observational)

Threshold tuning, fatigue control, evaluator interaction review, and observability metrics defined as operational guidelines — no code changes.

### 4.8 — Critical Stabilization Fixes

| Fix | Risk Before | Resolution | Files |
|-----|-------------|------------|-------|
| **Cooldown persistence** | **CRITICAL** — Dismissed non-replacement recommendations immediately returned on next evaluation. Aggregator cooldown filter was dead code. | `saveCooldown()` in repository; `_dismissRecommendation()` creates 7-day cooldown for all 7 types. Replacement keeps old `dismissedReplacementExerciseIds` for backward compat. | `program_memory_repository_io.dart`, `program_screen.dart` |
| **Null-safety** | `profile!` crash if user has no profile. | Early return `[]` when `profile == null`. | `program_notifier.dart` |
| **Sort order** | Spec violation — `priority` field was primary sort, `_priorityOrder[type]` secondary. Inactivity_very_strong(priority=3) sorted after recovery(priority=2). | Swapped: `_priorityOrder[type]` primary, `priority` field secondary, `exerciseId` tertiary. Now inactivity always first per spec. | `recommendation_aggregator.dart` |
| **Dead code** | `isCompletionTrendingDown`, `isHighFatigue`, `isInactive`, `persistentHardRatio` computed but unused. `EvaluationTrace.suppressed` always 0. | Removed 4 unused derived fields. Aggregator now computes per-type suppressed counts from global suppressed list. `copyWithSuppressed()` actively used. | `coaching_context.dart`, `recommendation_aggregator.dart` |

### Test Status (Post-Phase 4)

| Category | Count | Status |
|----------|-------|--------|
| Engine verification (Phase 3b) | 21 | Pass |
| Evaluator unit tests (7 evaluators) | 24 | Pass |
| Aggregator tests | 6 | Pass |
| Engine integration tests | 2 | Pass |
| Determinism golden snapshots | 8 | Pass |
| Replacement tests (deterministic + edge + lifecycle) | 30 | Pass |
| Cooldown lifecycle tests (new) | 8 | Pass |
| **Total** | **99** | **99/99** |
| Pre-existing failures (generate_program_test — SharedPreferences mock) | 3 | Unrelated, not fixed |
