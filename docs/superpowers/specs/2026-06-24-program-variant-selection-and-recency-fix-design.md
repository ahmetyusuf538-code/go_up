# Program Variant Selection + Recency Fix — Design Spec

> **Status:** In Review  
> **Date:** 2026-06-24  
> **Branch:** `workout-variety-generator` (already has SessionComposer, RecencyTracker, EffortClassifier, 275 tests)  
> **Goal:** Fix cross-session recency persistence (never saved), add program variant A/B/C selection UI, and add week-aware recency decay.

**Non-goals:** No changes to ExerciseSelector, ProgramExercise model, exercises.json, GoalRules, ExperienceRules, split/equipment/pain filtering. No visualization motor changes.

---

## 1. Bulgu 1 Fix: `RecencyRepository.save()` Never Called

### Root Cause

`ProgramBuilder.build()` calls `RecencyRepository.load()` but **never calls `save()`**. Every program generation starts with a fresh tracker. Cross-session exercise memory is zero — the variety engine's anti-repetition feature is completely non-functional.

### Fix: Save on Variant Selection

```
User clicks "Program Olustur"
  → program_notifier.dart:generateProgram()
  → ProgramGenerationServiceImpl.generate() × 3 (seeds: 0, 1, 2)
  → 3 Program objects (A, B, C)
  → ProgramVariantSelectionScreen (NEW)
  → User selects variant (e.g., B)
  → program_notifier.saveSelectedVariant(variantB)
      ├── _programRepository.saveProgram(variantB)
      ├── tracker.recordSession(variantB.exerciseIds)
      └── RecencyRepository.save(tracker)
  → Navigator pop back to program screen
```

### File Changes

| File | Change |
|------|--------|
| `program_notifier.dart:73-90` | `generateProgram()` → generate 3 variants, store in state, NOT auto-save |
| `program_notifier.dart` | NEW: `saveSelectedVariant(Program program)` — save + recency |
| `program_screen.dart:506-510` | `_generateProgram()` → navigate to variant selection instead of auto-save |
| `program_builder.dart` | `build()` → accept optional `seed` parameter (default: `DateTime.now().msSinceEpoch`) |
| `program_generation_service_impl.dart:27` | Pass seed through to `builder.build()` |

### seed Flow

```dart
// ProgramGenerationServiceImpl.generate(profile, exercises, {int? seed})
final builder = ProgramBuilder();
final program = builder.build(profile, filtered,
    adaptations: adaptations, seed: seed ?? 0);
```

```dart
// ProgramBuilder.build({required int seed})
final tracker = await RecencyRepository.load();
final sessionExercises = SessionComposer.composeStub(
    ..., seed: seed, ...);
```

Variant A: `seed = 0`, Variant B: `seed = 1`, Variant C: `seed = 2`. Different seeds → different deterministic jitter → different exercise selection.

---

## 2. Program Variant Selection (UI)

### New Files

| File | Purpose |
|------|---------|
| `lib/features/program_generation/presentation/screens/program_variant_selection_screen.dart` | 3-variant card picker |
| `lib/features/program_generation/presentation/viewmodels/program_variant_notifier.dart` | Holds 3 generated variants in state |

### Screen Design

```
┌─────────────────────────────┐
│    Program Sec              │
│                             │
│  ┌───────┐ ┌───────┐ ┌───────┐
│  │Var. A │ │Var. B │ │Var. C │
│  │3 gün  │ │3 gün  │ │3 gün  │
│  │12 egrz│ │11 egrz│ │12 egrz│
│  │       │ │       │ │       │
│  │[Sec]  │ │[Sec]  │ │[Sec]  │
│  └───────┘ └───────┘ └───────┘
└─────────────────────────────┘
```

Each card shows: day count, exercise count, first 3 exercise names per day (quick summary).

### Modified Files

| File | Change |
|------|--------|
| `program_notifier.dart` | NEW: `List<Program>? _variants` state, `generateVariants()`, `selectVariant(int index)` |
| `program_screen.dart:506` | `_generateProgram()` → `ref.read(programNotifierProvider.notifier).generateVariants()` → push `/program/variants` |

### Flow

```dart
// program_notifier.dart
final programVariantsProvider = StateNotifierProvider<ProgramVariantNotifier, AsyncValue<List<Program>?>>((ref) {
  return ProgramVariantNotifier(generationService: ProgramGenerationServiceImpl(), ...);
});

class ProgramVariantNotifier extends StateNotifier<AsyncValue<List<Program>?>> {
  Future<void> generateVariants() async {
    state = const AsyncValue.loading();
    final variants = <Program>[];
    for (var seed = 0; seed < 3; seed++) {
      final p = await _generationService.generate(profile, exercises, seed: seed);
      variants.add(p);
    }
    state = AsyncValue.data(variants);
  }

  Future<void> selectVariant(int index) async {
    final variants = state.value!;
    final selected = variants[index];
    await _programRepository.saveProgram(selected);
    
    // Recency fix: record selected exercises and persist
    final tracker = await RecencyRepository.load();
    final exerciseIds = <String>[];
    for (final day in selected.days.where((d) => !d.isRestDay)) {
      for (final pe in day.exercises.where((e) => e.phase == 'main')) {
        exerciseIds.add(pe.exercise.id);
      }
    }
    tracker.recordSession(exerciseIds);
    await RecencyRepository.save(tracker);
    
    state = const AsyncValue.data(null);
  }
}
```

---

## 3. Week-Aware RecencyTracker

### Penalty Formula

Current categories: `last1`, `last3`, `last7` (session-index based). Add same-week vs different-week distinction:

| Condition | Current | New (same week) | New (different week) |
|-----------|---------|------------------|----------------------|
| Within last 1 session | -15 | **-20** (aynı hafta) | **-10** (farklı hafta) |
| Within last 3 sessions | -8 | **-12** (aynı hafta) | **-5** (farklı hafta) |
| Within last 7 sessions | -3 | **-5** (aynı hafta) | **-2** (farklı hafta) |

**Rationale:** Aynı hafta içinde tekrar görmek, farklı haftada görmekten daha rahatsız edici. Ancak farklı haftada bile tamamen serbest bırakmıyoruz (5-10 hafta önce görmüş olmak hala light penalty getiriyor).

### API Change

```dart
class RecencyTracker {
  // ... existing fields ...

  int _weekIndex = 0;                      // NEW

  int get weekIndex => _weekIndex;         // NEW

  void recordSession(List<String> exerciseIds, {int? weekIndex}) {  // NEW param
    _sessionIndex++;
    _weekIndex = weekIndex ?? _weekIndex + 1;  // auto-increment if not provided
    // ... existing logic ...
  }

  // NEW return type with week info
  ({bool last1, bool last3, bool last7, bool sameWeek}) getRecency(String exerciseId) {
    final idx = _lastSeen[exerciseId];
    if (idx == null) return (last1: false, last3: false, last7: false, sameWeek: false);
    final diff = _sessionIndex - idx;
    final sameWeek = _weekIndex == _lastSeenWeek[exerciseId];  // NEW
    return (last1: diff <= 1, last3: diff <= 3, last7: diff <= 7, sameWeek: sameWeek);
  }

  void restore(Map<String, int> lastSeen, int sessionIndex, {int weekIndex = 0}) {  // NEW param
    // ... existing logic ...
    _weekIndex = weekIndex;
  }

  Map<String, int> get lastSeenWeek => ...;  // NEW: per-exercise week tracking
}
```

### File Changes for Week-Awareness

| File | Change |
|------|--------|
| `recency_tracker.dart` | `_weekIndex`, `_lastSeenWeek`, `recordSession(ids, {weekIndex})`, `getRecency()` → add `sameWeek`, `restore()` → add `weekIndex` |
| `recency_repository.dart` | save/load: serialize `lastSeenWeek` and `weekIndex` |
| `session_composer.dart:110-125` | `_score()`: use `sameWeek` for penalty multipliers |
| `program_notifier.dart` (NEW) | `selectVariant()`: pass week info to `tracker.recordSession()` |

### SessionComposer Score Update

```dart
int _score(_ComposableExercise e) {
  var s = 0;
  if (!_usedPatterns.contains(e.movementPattern)) s += 20;

  final recency = _tracker.getRecency(e.id);
  if (recency.last1) {
    s -= recency.sameWeek ? 20 : 10;
  } else if (recency.last3) {
    s -= recency.sameWeek ? 12 : 5;
  } else if (recency.last7) {
    s -= recency.sameWeek ? 5 : 2;
  }

  // ... rest unchanged ...
}
```

---

## 4. Dependency Order (Implementation Sequence)

```
Task 1: Week-aware RecencyTracker (add _weekIndex, update restore/recordSession/getRecency)
Task 2: RecencyRepository week serialization (save/load _weekIndex + _lastSeenWeek)
Task 3: SessionComposer score update (sameWeek penalty, new formula)
Task 4: seed parameter plumbing (through ProgramGenerationServiceImpl → ProgramBuilder)
Task 5: Program Variant Selection (new screen + notifier, generate 3 → show → select → save+recency)
Task 6: Edge-case tests + full verification
```

Task 1-3 can be done together. Task 4-5 depend on 1-3 being complete. Task 5 depends on Task 4.

---

## 5. Breaking Change Risks

### Verified: Zero Breaking Changes

| Concern | Verification | Result |
|---------|-------------|--------|
| `ProgramBuilder.build()` adds `{int seed = 0}` | All callers use `ProgramGenerationServiceImpl.generate()` (service adds `seed:` automatically) | ✅ 0 tests break |
| `RecencyTracker.restore()` adds `{int weekIndex = 0}` | Opsiyonel parametre, mevcut çağrılar çalışır | ✅ 0 tests break |
| `RecencyTracker.getRecency()` adds `sameWeek` field | Destructuring ignores extra fields | ✅ 0 tests break |
| `engine_verification_test.dart` (21 tests) | All call `generate()`, not `builder.build()` | ✅ 0 affected |
| `generate_program_test.dart` (3 tests) | Pool = 5 after filtering (<8 SessionComposer threshold), uses ExerciseSelector fallback | ✅ 0 affected |
| `session_composer_test.dart` (9 tests) | Calls `composeStub()` directly, no builder dependency | ✅ 0 affected |
| `recency_tracker_test.dart` (7 tests) | `recordSession()` unchanged (optional param), `restore()` adds defaulted param | ✅ 0 affected |
| `effort_classifier_test.dart` (8 tests) | No changes | ✅ 0 affected |

**Total existing tests broken: 0.** Only new tests need to be added.

---

## 6. New Test Scenarios

**recency_tracker_test.dart (add 3 tests):**
- `sameWeek is true when exercise seen in current week`
- `sameWeek is false when exercise seen in different week`
- `recordSession auto-increments weekIndex when not provided`

**session_composer_test.dart (add 1 test):**
- `sameWeek recency penalty is higher than crossWeek penalty for last1 exercise`

**program_notifier test (NEW file):**
- `generateVariants produces 3 distinct programs`
- `selectVariant saves selected program and calls RecencyRepository.save()`
- `selectVariant does NOT save unselected variants`
- `variants have different exercise lists (different seeds produce different outputs)`

---

## 7. Success Criteria
- [ ] `RecencyRepository.save()` called after variant selection — cross-session recency works
- [ ] Week-aware penalties differentiate same-week vs different-week
- [ ] 3 program variants generated with different seeds, user picks one
- [ ] Unselected variants never persisted or tracked
- [ ] All 275 existing tests still pass (after seed/restore param updates)
- [ ] New tests cover save flow, sameWeek penalty, variant selection
- [ ] `flutter analyze` clean
