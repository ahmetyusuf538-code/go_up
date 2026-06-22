# Phase 3c: Unified Deterministic Coaching Engine — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace scattered `ProgramIntelligence` evaluation with 7 isolated evaluators orchestrated by a unified `CoachingEngine` with centralized `RecommendationAggregator`.

**Architecture:** 7 pure evaluators (inactivity, consistency, progression, recovery, replacement, plateau, variety) receive immutable `CoachingContext`, return `List<CoachingRecommendation>`. `RecommendationAggregator` handles dedup/cooldown/sort/cap. `CoachingEngine` orchestrates. `ProgramIntelligence` becomes deprecated wrapper.

**Tech Stack:** Dart 3.9, flutter_test, freezed models, SharedPreferences (via JsonStore)

---

## File Map

```
lib/features/program_generation/domain/services/coaching/
├── models/                              (NEW directory)
│   ├── recommendation_type.dart         (NEW — enum)
│   ├── recommendation_priority.dart     (NEW — enum)
│   ├── recommendation_cooldown.dart     (NEW — data class)
│   ├── coaching_context.dart            (NEW — immutable context)
│   └── evaluation_result.dart           (NEW — wrapper)
├── engine/                              (NEW directory)
│   ├── signal_evaluator.dart            (NEW — abstract contract)
│   ├── coaching_engine.dart             (NEW — orchestrator)
│   ├── recommendation_aggregator.dart   (NEW — dedup/sort/cap)
│   └── evaluators/                      (NEW directory)
│       ├── behavioral/                  (NEW)
│       │   ├── inactivity_evaluator.dart
│       │   └── consistency_evaluator.dart
│       └── performance/                 (NEW)
│           ├── progression_evaluator.dart
│           ├── recovery_evaluator.dart
│           ├── replacement_evaluator.dart
│           ├── plateau_evaluator.dart
│           └── variety_evaluator.dart
├── coaching_recommendation.dart         (MODIFY — use RecommendationType)
├── program_memory.dart                  (MODIFY — add cooldowns)
└── program_intelligence.dart            (MODIFY — deprecated wrapper)

lib/features/program_generation/presentation/viewmodels/
└── program_notifier.dart                (MODIFY — compute CoachingContext)

test/features/program_generation/
├── coaching/evaluators/                 (NEW — 7 evaluator test files)
├── coaching/aggregator_test.dart        (NEW)
├── coaching/engine_integration_test.dart(NEW)
└── coaching/program_intelligence_regression_test.dart (NEW)
```

---

### Task 1: RecommendationType enum

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/models/recommendation_type.dart`

- [ ] **Step 1: Write the file**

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

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/models/recommendation_type.dart
git commit -m "feat: add RecommendationType enum"
```

---

### Task 2: RecommendationPriority enum

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/models/recommendation_priority.dart`

- [ ] **Step 1: Write the file**

```dart
enum RecommendationPriority {
  critical,
  high,
  medium,
  low,
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/models/recommendation_priority.dart
git commit -m "feat: add RecommendationPriority enum"
```

---

### Task 3: RecommendationCooldown model

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/models/recommendation_cooldown.dart`

- [ ] **Step 1: Write the file**

```dart
import 'recommendation_type.dart';

class RecommendationCooldown {
  final RecommendationType type;
  final String? targetId;
  final DateTime expiresAt;

  const RecommendationCooldown({
    required this.type,
    this.targetId,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool matches(RecommendationType otherType, String? otherTargetId) =>
      type == otherType && targetId == otherTargetId;

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'targetId': targetId,
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory RecommendationCooldown.fromJson(Map<String, dynamic> json) =>
      RecommendationCooldown(
        type: RecommendationType.values.byName(json['type'] as String),
        targetId: json['targetId'] as String?,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
      );
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/models/recommendation_cooldown.dart
git commit -m "feat: add RecommendationCooldown model"
```

---

### Task 4: CoachingContext model

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/models/coaching_context.dart`

- [ ] **Step 1: Write the file**

```dart
import '../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../../exercise_library/domain/models/exercise.dart';
import '../../../../onboarding/domain/models/user_profile.dart';
import '../../../../workout/domain/models/workout_session.dart';
import '../../../domain/models/program.dart';
import '../program_memory.dart';

class CoachingContext {
  final UserProfile profile;
  final Program? activeProgram;
  final List<WorkoutSession> sessions;
  final ProgramMemory memory;
  final DateTime now;
  final Map<String, ExerciseAdaptation> adaptations;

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

  final bool isCompletionTrendingDown;
  final bool isHighFatigue;
  final bool isInactive;
  final bool levelUpEligible;

  const CoachingContext({
    required this.profile,
    this.activeProgram,
    required this.sessions,
    required this.memory,
    required this.now,
    required this.adaptations,
    required this.completionRate,
    required this.totalPlannedWorkouts,
    required this.totalCompletedWorkouts,
    required this.hardRatio,
    required this.inactivityDays,
    required this.recentExerciseIds,
    this.lastCompletionRate = 0,
    this.secondLastCompletionRate = 0,
    this.completedPrograms = 0,
    this.totalAdaptationEvents = 0,
    this.isCompletionTrendingDown = false,
    this.isHighFatigue = false,
    this.isInactive = false,
    this.levelUpEligible = false,
  });

  factory CoachingContext.compute({
    required UserProfile profile,
    required Program? activeProgram,
    required List<WorkoutSession> sessions,
    required ProgramMemory memory,
    required Map<String, ExerciseAdaptation> adaptations,
    required int completedPrograms,
    required double lastCompletionRate,
    required double secondLastCompletionRate,
    required Set<String> recentExerciseIds,
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    final planned = activeProgram?.days.where((d) => !d.isRestDay).length ?? 0;
    final completed = sessions.where((s) => s.isCompleted).length;
    final rate = planned > 0 ? completed / planned : 0.0;

    int hardCount = 0;
    int persistentHardCount = 0;
    int adaptationEvents = 0;
    for (final a in adaptations.values) {
      adaptationEvents += a.totalUseCount;
      if (a.weightedDifficulty > 0.5) {
        hardCount++;
        if (a.totalUseCount >= 3) persistentHardCount++;
      }
    }
    final hardR = adaptations.isNotEmpty
        ? hardCount / adaptations.length
        : 0.0;
    final persistentHardR = adaptations.isNotEmpty
        ? persistentHardCount / adaptations.length
        : 0.0;

    DateTime? lastCompleted;
    for (final s in sessions.where((s) => s.isCompleted)) {
      final at = s.completedAt ?? s.startedAt;
      if (lastCompleted == null || at.isAfter(lastCompleted)) {
        lastCompleted = at;
      }
    }
    final inactiveDays = lastCompleted != null
        ? n.difference(lastCompleted).inDays
        : 999;

    final avgRate = (lastCompletionRate + secondLastCompletionRate) / 2;
    final lvlEligible =
        (profile.experienceLevel.name == 'beginner' &&
                completedPrograms >= 3 && avgRate >= 0.8) ||
            (profile.experienceLevel.name == 'intermediate' &&
                completedPrograms >= 5 && avgRate >= 0.8);

    return CoachingContext(
      profile: profile,
      activeProgram: activeProgram,
      sessions: sessions,
      memory: memory,
      now: n,
      adaptations: adaptations,
      completionRate: rate,
      totalPlannedWorkouts: planned,
      totalCompletedWorkouts: completed,
      hardRatio: hardR,
      inactivityDays: inactiveDays,
      recentExerciseIds: recentExerciseIds,
      lastCompletionRate: lastCompletionRate,
      secondLastCompletionRate: secondLastCompletionRate,
      completedPrograms: completedPrograms,
      totalAdaptationEvents: adaptationEvents,
      isCompletionTrendingDown:
          secondLastCompletionRate > 0 && lastCompletionRate < secondLastCompletionRate,
      isHighFatigue: hardR > 0.3 || persistentHardR > 0.2,
      isInactive: inactiveDays > 0,
      levelUpEligible: lvlEligible,
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/models/coaching_context.dart
git commit -m "feat: add CoachingContext model with precomputed derived metrics"
```

---

### Task 5: EvaluationResult wrapper

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/models/evaluation_result.dart`

- [ ] **Step 1: Write the file**

```dart
import '../coaching_recommendation.dart';

class EvaluationResult {
  final List<CoachingRecommendation> recommendations;

  const EvaluationResult({required this.recommendations});

  const EvaluationResult.empty() : recommendations = const [];
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/models/evaluation_result.dart
git commit -m "feat: add EvaluationResult wrapper"
```

---

### Task 6: Update ProgramMemory with cooldowns

**Files:**
- Modify: `lib/features/program_generation/domain/services/coaching/program_memory.dart`

- [ ] **Step 1: Update ProgramMemory class — add cooldowns field and withCooldown method**

Read the file first. The current file starts at line 1 with `class ProgramMemory {`.

Replace the entire class body:

```dart
class ProgramMemory {
  final DateTime? lastCompletedAt;
  final Map<String, String> replacementPreferences;
  final List<String> dismissedReplacementExerciseIds;
  final List<RecommendationCooldown> cooldowns;

  const ProgramMemory({
    this.lastCompletedAt,
    this.replacementPreferences = const {},
    this.dismissedReplacementExerciseIds = const [],
    this.cooldowns = const [],
  });

  ProgramMemory withCompletion(DateTime completedAt) => ProgramMemory(
        lastCompletedAt: completedAt,
        replacementPreferences: replacementPreferences,
        dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
        cooldowns: cooldowns,
      );

  ProgramMemory withReplacement(String exerciseId, String replacementId) {
    final prefs = Map<String, String>.from(replacementPreferences);
    prefs[exerciseId] = replacementId;
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: prefs,
      dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
      cooldowns: cooldowns,
    );
  }

  ProgramMemory withDismissedReplacement(String exerciseId) {
    final dismissed =
        List<String>.from(dismissedReplacementExerciseIds);
    if (!dismissed.contains(exerciseId)) dismissed.add(exerciseId);
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: replacementPreferences,
      dismissedReplacementExerciseIds: dismissed,
      cooldowns: cooldowns,
    );
  }

  ProgramMemory withCooldown(RecommendationCooldown c) {
    final updated = List<RecommendationCooldown>.from(cooldowns);
    updated.removeWhere((existing) => existing.matches(c.type, c.targetId));
    updated.add(c);
    return ProgramMemory(
      lastCompletedAt: lastCompletedAt,
      replacementPreferences: replacementPreferences,
      dismissedReplacementExerciseIds: dismissedReplacementExerciseIds,
      cooldowns: updated,
    );
  }

  ProgramMemory clearReplacements() => ProgramMemory(
        lastCompletedAt: lastCompletedAt,
        replacementPreferences: const {},
        dismissedReplacementExerciseIds: const [],
        cooldowns: cooldowns,
      );

  Map<String, dynamic> toJson() => {
        'lastCompletedAt': lastCompletedAt?.toIso8601String(),
        'replacementPreferences': replacementPreferences,
        'dismissedReplacementExerciseIds': dismissedReplacementExerciseIds,
        'cooldowns': cooldowns.map((c) => c.toJson()).toList(),
      };

  factory ProgramMemory.fromJson(Map<String, dynamic> json) {
    final dismissed = List<String>.from(
        json['dismissedReplacementExerciseIds'] as List? ??
            json['dismissedReplacementIds'] as List? ??
            []);
    final cooldownsList = (json['cooldowns'] as List?)
            ?.map((c) =>
                RecommendationCooldown.fromJson(c as Map<String, dynamic>))
            .toList() ??
        [];
    return ProgramMemory(
      lastCompletedAt: json['lastCompletedAt'] != null
          ? DateTime.parse(json['lastCompletedAt'] as String)
          : null,
      replacementPreferences: Map<String, String>.from(
          json['replacementPreferences'] as Map? ?? {}),
      dismissedReplacementExerciseIds: dismissed,
      cooldowns: cooldownsList,
    );
  }
}
```

Add import at the top:

```dart
import 'models/recommendation_cooldown.dart';
```

- [ ] **Step 2: Run existing tests to verify no regression**

```bash
flutter test test/features/program_generation/replacement_lifecycle_test.dart test/features/program_generation/replacement_edge_case_test.dart
```
Expected: all pass

- [ ] **Step 3: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/program_memory.dart
git commit -m "feat: add cooldowns field to ProgramMemory"
```

---

### Task 7: Update CoachingRecommendation to use RecommendationType enum

**Files:**
- Modify: `lib/features/program_generation/domain/services/coaching/coaching_recommendation.dart`

- [ ] **Step 1: Update CoachingRecommendation class**

Replace the file content:

```dart
import '../models/recommendation_type.dart';

class CoachingRecommendation {
  final String id;
  final RecommendationType type;
  final String title;
  final String message;
  final int priority;
  final String? exerciseId;
  final String? replacementId;

  const CoachingRecommendation({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.priority = 1,
    this.exerciseId,
    this.replacementId,
  });

  @Deprecated('Use RecommendationType.progression instead')
  static const typeLevelUp = 'level_up';
  @Deprecated('Use RecommendationType.recovery instead')
  static const typeDeload = 'deload';
  @Deprecated('Use RecommendationType.replacement instead')
  static const typeReplace = 'replace';
  @Deprecated('Use RecommendationType.consistency instead')
  static const typeConsistency = 'consistency';
  @Deprecated('Use RecommendationType.variety instead')
  static const typeVariety = 'variety';
}
```

- [ ] **Step 2: Update all references in the codebase that use the string constants**

Find all uses of `CoachingRecommendation.typeLevelUp`, `CoachingRecommendation.typeReplace`, etc. in:

- `program_screen.dart` — replace `CoachingRecommendation.typeLevelUp` with `RecommendationType.progression`, `CoachingRecommendation.typeReplace` with `RecommendationType.replacement`, `CoachingRecommendation.typeDeload` with `RecommendationType.recovery`
- `program_intelligence.dart` — replace string constants with enum values

In `program_screen.dart` (lines 560-597):

```dart
// Replace:
recommendation.type == CoachingRecommendation.typeLevelUp
// With:
recommendation.type == RecommendationType.progression

// Replace:
recommendation.type == CoachingRecommendation.typeDeload
// With:
recommendation.type == RecommendationType.recovery

// Replace:
recommendation.type == CoachingRecommendation.typeReplace
// With:
recommendation.type == RecommendationType.replacement
```

In `program_intelligence.dart`, update the three recommendation constructors to use enum values:

```dart
// In _checkAdvancement — replace:
type: CoachingRecommendation.typeLevelUp,
// With:
type: RecommendationType.progression,

// In _checkDeload — replace:
type: CoachingRecommendation.typeDeload,
// With:
type: RecommendationType.recovery,
```

Update `findReplacements` to use enum:

```dart
// Replace:
type: CoachingRecommendation.typeReplace,
// With:
type: RecommendationType.replacement,
```

Add import to `program_intelligence.dart`:
```dart
import 'models/recommendation_type.dart';
```

Add import to `program_screen.dart`:
```dart
import '../../domain/services/coaching/models/recommendation_type.dart';
```

- [ ] **Step 3: Run flutter analyze to catch missed references**

```bash
flutter analyze lib/features/program_generation/
```
Expected: no errors

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/coaching_recommendation.dart lib/features/program_generation/domain/services/coaching/program_intelligence.dart lib/features/program_generation/presentation/screens/program_screen.dart
git commit -m "feat: migrate CoachingRecommendation to RecommendationType enum"
```

---

### Task 8: SignalEvaluator abstract contract

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/signal_evaluator.dart`

- [ ] **Step 1: Write the file**

```dart
import '../coaching_recommendation.dart';
import '../models/coaching_context.dart';

abstract class SignalEvaluator {
  List<CoachingRecommendation> evaluate(CoachingContext context);
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/signal_evaluator.dart
git commit -m "feat: add SignalEvaluator abstract contract"
```

---

### Task 9: InactivitySignalEvaluator

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart`

- [ ] **Step 1: Write the file**

```dart
import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class InactivitySignalEvaluator extends SignalEvaluator {
  const InactivitySignalEvaluator();

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    final days = context.inactivityDays;
    if (days < 7) return [];

    if (days >= 30) {
      return [
        CoachingRecommendation(
          id: 'inactivity_very_strong',
          type: RecommendationType.inactivity,
          title: 'Uzun suredir antrenman yapmadin',
          message:
              '30 gundur hic antrenman yapmadin. Yeni bir program olusturarak taze bir baslangic yapmak ister misin?',
          priority: 3,
        ),
      ];
    }

    if (days >= 14) {
      return [
        CoachingRecommendation(
          id: 'inactivity_strong',
          type: RecommendationType.inactivity,
          title: 'Antrenmanlara ara verdin',
          message:
              '2 haftadir antrenman yapmadin. Hafif bir programla yeniden baslamak ister misin? Recovery haftasi iyi bir baslangic olabilir.',
          priority: 2,
        ),
      ];
    }

    return [
      CoachingRecommendation(
        id: 'inactivity_soft',
        type: RecommendationType.inactivity,
        title: 'Antrenmanini kacirdin',
        message:
            'Son antrenmaninin uzerinden 1 hafta gecti. Kucuk bir hatirlatma — kaldigin yerden devam edebilirsin.',
        priority: 1,
      ),
    ];
  }
}
```

- [ ] **Step 2: Write the test**

Create: `test/features/program_generation/coaching/evaluators/inactivity_evaluator_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';

void main() {
  late UserProfile profile;

  setUp(() {
    profile = UserProfile(
      age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner,
      location: WorkoutLocation.gym, goal: Goal.buildMuscle,
      sessionDuration: 45, daysPerWeek: 3, activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );
  });

  CoachingContext _context({required int inactivityDays}) {
    return CoachingContext(
      profile: profile,
      sessions: [],
      memory: const ProgramMemory(),
      now: DateTime.now(),
      adaptations: {},
      completionRate: 0,
      totalPlannedWorkouts: 0,
      totalCompletedWorkouts: 0,
      hardRatio: 0,
      inactivityDays: inactivityDays,
      recentExerciseIds: {},
      isInactive: inactivityDays > 0,
    );
  }

  test('no recommendation under 7 days', () {
    final ctx = _context(inactivityDays: 5);
    final result = const InactivitySignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('soft nudge at 7 days', () {
    final ctx = _context(inactivityDays: 7);
    final result = const InactivitySignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.type, RecommendationType.inactivity);
    expect(result.first.id, 'inactivity_soft');
  });

  test('strong nudge at 14 days', () {
    final ctx = _context(inactivityDays: 14);
    final result = const InactivitySignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.id, 'inactivity_strong');
  });

  test('very strong nudge at 30 days', () {
    final ctx = _context(inactivityDays: 30);
    final result = const InactivitySignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.id, 'inactivity_very_strong');
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/evaluators/inactivity_evaluator_test.dart
```
Expected: all 4 pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart test/features/program_generation/coaching/evaluators/inactivity_evaluator_test.dart
git commit -m "feat: add InactivitySignalEvaluator with tiered detection (7/14/30d)"
```

---

### Task 10: ConsistencySignalEvaluator

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart`
- Create: `test/features/program_generation/coaching/evaluators/consistency_evaluator_test.dart`

- [ ] **Step 1: Write the evaluator**

```dart
import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class ConsistencySignalEvaluator extends SignalEvaluator {
  const ConsistencySignalEvaluator();

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.completionRate >= 0.6) return [];
    if (context.totalPlannedWorkouts < 4) return [];
    if (context.inactivityDays < 5) {
      final sessions = context.sessions;
      if (sessions.isEmpty) return [];
      sessions.sort((a, b) => a.startedAt.compareTo(b.startedAt));
      final planned = context.totalPlannedWorkouts;
      final lastTwo = sessions.skip(sessions.length - 2).toList();
      final bothMissed = lastTwo.every((s) => !s.isCompleted);
      if (!bothMissed) return [];
    }

    return [
      CoachingRecommendation(
        id: 'consistency_nudge',
        type: RecommendationType.consistency,
        title: 'Antrenman temponu dusurme',
        message:
            'Son programinda tamamlanma oranin dustu. Kucuk adimlarla devam et — her antrenman onemlidir.',
        priority: 1,
      ),
    ];
  }
}
```

- [ ] **Step 2: Write the test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  late UserProfile profile;

  setUp(() {
    profile = UserProfile(
      age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner,
      location: WorkoutLocation.gym, goal: Goal.buildMuscle,
      sessionDuration: 45, daysPerWeek: 3, activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );
  });

  test('no trigger with high completion rate', () {
    final ctx = CoachingContext(
      profile: profile, sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.8, totalPlannedWorkouts: 5, totalCompletedWorkouts: 4,
      hardRatio: 0, inactivityDays: 0, recentExerciseIds: {},
    );
    final result = const ConsistencySignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('no trigger with too few planned workouts', () {
    final ctx = CoachingContext(
      profile: profile, sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.4, totalPlannedWorkouts: 3, totalCompletedWorkouts: 1,
      hardRatio: 0, inactivityDays: 0, recentExerciseIds: {},
    );
    final result = const ConsistencySignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('triggers when low completion + inactivity', () {
    final ctx = CoachingContext(
      profile: profile, sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.4, totalPlannedWorkouts: 5, totalCompletedWorkouts: 2,
      hardRatio: 0, inactivityDays: 7, recentExerciseIds: {},
    );
    final result = const ConsistencySignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.id, 'consistency_nudge');
  });

  test('triggers when low completion + last 2 missed', () {
    final sessions = [
      WorkoutSession(id: 1, programId: 1, dayId: 1,
          startedAt: DateTime(2026, 6, 10), isCompleted: false,
          durationSeconds: 0, totalSetsCompleted: 0, setLogs: []),
      WorkoutSession(id: 2, programId: 1, dayId: 2,
          startedAt: DateTime(2026, 6, 12), isCompleted: false,
          durationSeconds: 0, totalSetsCompleted: 0, setLogs: []),
      WorkoutSession(id: 3, programId: 1, dayId: 3,
          startedAt: DateTime(2026, 6, 14), isCompleted: false,
          durationSeconds: 0, totalSetsCompleted: 0, setLogs: []),
    ];
    final ctx = CoachingContext(
      profile: profile, sessions: sessions, memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.4, totalPlannedWorkouts: 5, totalCompletedWorkouts: 2,
      hardRatio: 0, inactivityDays: 3, recentExerciseIds: {},
    );
    final result = const ConsistencySignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/evaluators/consistency_evaluator_test.dart
```
Expected: all 4 pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart test/features/program_generation/coaching/evaluators/consistency_evaluator_test.dart
git commit -m "feat: add ConsistencySignalEvaluator"
```

---

### Task 11: ProgressionSignalEvaluator (refactor from _checkAdvancement)

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart`
- Create: `test/features/program_generation/coaching/evaluators/progression_evaluator_test.dart`

- [ ] **Step 1: Write the evaluator**

```dart
import '../../../../../../../core/domain/enums.dart';
import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class ProgressionSignalEvaluator extends SignalEvaluator {
  const ProgressionSignalEvaluator();

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    final avgRate =
        (context.lastCompletionRate + context.secondLastCompletionRate) / 2;

    if (context.profile.experienceLevel == ExperienceLevel.beginner) {
      if (context.completedPrograms >= 3 && avgRate >= 0.8) {
        return [
          const CoachingRecommendation(
            id: 'advance_beginner_to_intermediate',
            type: RecommendationType.progression,
            title: 'Intermediate seviyeye gecmeye hazirsin',
            message:
                '3 programi yuksek tamamlanma oraniyla bitirdin. Deneyim seviyeni Intermediate yapmak ister misin?',
            priority: 2,
          ),
        ];
      }
    }

    if (context.profile.experienceLevel == ExperienceLevel.intermediate) {
      if (context.completedPrograms >= 5 && avgRate >= 0.8) {
        return [
          const CoachingRecommendation(
            id: 'advance_intermediate_to_advanced',
            type: RecommendationType.progression,
            title: 'Advanced seviyeye gecmeye hazirsin',
            message:
                '5 programi yuksek tamamlanma oraniyla bitirdin. Deneyim seviyeni Advanced yapmak ister misin?',
            priority: 2,
          ),
        ];
      }
    }

    return [];
  }
}
```

- [ ] **Step 2: Write the test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';

UserProfile _profile(ExperienceLevel level) => UserProfile(
  age: 30, gender: Gender.male, experienceLevel: level,
  location: WorkoutLocation.gym, goal: Goal.buildMuscle,
  sessionDuration: 45, daysPerWeek: 3,
  activityLevel: ActivityLevel.moderatelyActive, painRegions: [],
);

CoachingContext _ctx({required ExperienceLevel level, required int completedPrograms, required double lastRate, required double secondLastRate}) {
  return CoachingContext(
    profile: _profile(level), sessions: [], memory: const ProgramMemory(),
    now: DateTime.now(), adaptations: {},
    completionRate: 0, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
    hardRatio: 0, inactivityDays: 0, recentExerciseIds: {},
    completedPrograms: completedPrograms, lastCompletionRate: lastRate,
    secondLastCompletionRate: secondLastRate,
  );
}

void main() {
  test('beginner not eligible with <3 programs', () {
    final ctx = _ctx(level: ExperienceLevel.beginner, completedPrograms: 2, lastRate: 0.9, secondLastRate: 0.9);
    final result = const ProgressionSignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('beginner eligible at 3 programs with >=80%', () {
    final ctx = _ctx(level: ExperienceLevel.beginner, completedPrograms: 3, lastRate: 0.85, secondLastRate: 0.85);
    final result = const ProgressionSignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.id, 'advance_beginner_to_intermediate');
  });

  test('intermediate not eligible with <5 programs', () {
    final ctx = _ctx(level: ExperienceLevel.intermediate, completedPrograms: 4, lastRate: 0.85, secondLastRate: 0.85);
    final result = const ProgressionSignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('intermediate eligible at 5 programs with >=80%', () {
    final ctx = _ctx(level: ExperienceLevel.intermediate, completedPrograms: 5, lastRate: 0.85, secondLastRate: 0.85);
    final result = const ProgressionSignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.id, 'advance_intermediate_to_advanced');
  });

  test('not eligible with low completion rate', () {
    final ctx = _ctx(level: ExperienceLevel.beginner, completedPrograms: 3, lastRate: 0.7, secondLastRate: 0.7);
    final result = const ProgressionSignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/evaluators/progression_evaluator_test.dart
```
Expected: all 5 pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart test/features/program_generation/coaching/evaluators/progression_evaluator_test.dart
git commit -m "feat: refactor _checkAdvancement into ProgressionSignalEvaluator"
```

---

### Task 12: RecoverySignalEvaluator (refactor from _checkDeload)

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart`
- Create: `test/features/program_generation/coaching/evaluators/recovery_evaluator_test.dart`

- [ ] **Step 1: Write the evaluator**

```dart
import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class RecoverySignalEvaluator extends SignalEvaluator {
  const RecoverySignalEvaluator();

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.adaptations.length < 4) return [];

    int persistentHardCount = 0;
    for (final a in context.adaptations.values) {
      if (a.weightedDifficulty > 0.5 && a.totalUseCount >= 3) {
        persistentHardCount++;
      }
    }
    final persistentRatio =
        persistentHardCount / context.adaptations.length;

    if ((context.hardRatio > 0.4 && context.completionRate < 0.7) ||
        persistentRatio > 0.3) {
      return [
        const CoachingRecommendation(
          id: 'deload_recommended',
          type: RecommendationType.recovery,
          title: 'Recovery haftasi ister misin?',
          message:
              'Son programda zorlandigin goruluyor. Bir sonraki programina recovery haftasi eklemek toparlanmani hizlandirabilir.',
          priority: 2,
        ),
      ];
    }

    return [];
  }
}
```

- [ ] **Step 2: Write the test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';

UserProfile _profile() => UserProfile(
  age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner,
  location: WorkoutLocation.gym, goal: Goal.buildMuscle,
  sessionDuration: 45, daysPerWeek: 3,
  activityLevel: ActivityLevel.moderatelyActive, painRegions: [],
);

void main() {
  test('no trigger with <4 adaptations', () {
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(),
      adaptations: {'a': ExerciseAdaptation(exerciseId: 'a', recentDifficulties: ['hard'], totalUseCount: 3)},
      completionRate: 0.5, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0.8, inactivityDays: 0, recentExerciseIds: {},
    );
    final result = const RecoverySignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('triggers with high hard ratio + low completion', () {
    final adaptations = {
      'a': ExerciseAdaptation(exerciseId: 'a', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'b': ExerciseAdaptation(exerciseId: 'b', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'c': ExerciseAdaptation(exerciseId: 'c', recentDifficulties: ['ok', 'ok', 'ok'], totalUseCount: 3),
      'd': ExerciseAdaptation(exerciseId: 'd', recentDifficulties: ['ok', 'ok', 'ok'], totalUseCount: 3),
      'e': ExerciseAdaptation(exerciseId: 'e', recentDifficulties: ['hard', 'hard', 'ok'], totalUseCount: 3),
    };
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: adaptations,
      completionRate: 0.5, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0.6, inactivityDays: 0, recentExerciseIds: {},
    );
    final result = const RecoverySignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.id, 'deload_recommended');
  });

  test('triggers with high persistent hard ratio', () {
    final adaptations = {
      'a': ExerciseAdaptation(exerciseId: 'a', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'b': ExerciseAdaptation(exerciseId: 'b', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'c': ExerciseAdaptation(exerciseId: 'c', recentDifficulties: ['ok', 'ok', 'ok'], totalUseCount: 1),
      'd': ExerciseAdaptation(exerciseId: 'd', recentDifficulties: ['ok', 'ok', 'ok'], totalUseCount: 1),
      'e': ExerciseAdaptation(exerciseId: 'e', recentDifficulties: ['ok', 'ok', 'ok'], totalUseCount: 1),
    };
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: adaptations,
      completionRate: 0.9, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0.4, inactivityDays: 0, recentExerciseIds: {},
    );
    final result = const RecoverySignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/evaluators/recovery_evaluator_test.dart
```
Expected: all 3 pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart test/features/program_generation/coaching/evaluators/recovery_evaluator_test.dart
git commit -m "feat: refactor _checkDeload into RecoverySignalEvaluator"
```

---

### Task 13: ReplacementSignalEvaluator (refactor from findReplacements)

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart`
- Create: `test/features/program_generation/coaching/evaluators/replacement_evaluator_test.dart`

- [ ] **Step 1: Extract ExerciseCatalog interface**

Create `lib/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart`:

```dart
import '../../../../../exercise_library/domain/models/exercise.dart';

abstract class ExerciseCatalog {
  List<Exercise> get availableExercises;
  Exercise? getById(String id);
}
```

- [ ] **Step 2: Write the evaluator**

```dart
import '../../../../../../../core/domain/enums.dart';
import '../../../../../exercise_library/domain/models/exercise.dart';
import '../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../exercise_catalog.dart';
import '../../signal_evaluator.dart';

class ReplacementSignalEvaluator extends SignalEvaluator {
  final ExerciseCatalog catalog;

  static const _coreCompounds = {
    'ex_legs_001', 'ex_legs_002', 'ex_legs_003',
    'ex_chest_001', 'ex_chest_002',
    'ex_back_001', 'ex_back_003', 'ex_back_005',
  };

  const ReplacementSignalEvaluator({required this.catalog});

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.memory.replacementPreferences.isNotEmpty) return [];

    final available = catalog.availableExercises;
    if (available.isEmpty) return [];

    for (final a in context.adaptations.values) {
      if (context.memory.dismissedReplacementExerciseIds
          .contains(a.exerciseId)) continue;

      final isCoreCompound = _coreCompounds.contains(a.exerciseId);
      final threshold = isCoreCompound ? 0.75 : 0.5;

      if (a.weightedDifficulty <= threshold) continue;
      if (a.totalUseCount < 2) continue;
      if (isCoreCompound && a.totalUseCount < 3) continue;

      final hardEx = available.firstWhere(
        (e) => e.id == a.exerciseId,
        orElse: () => available.first,
      );
      if (hardEx.id != a.exerciseId) continue;

      final replacement = _findReplacement(
        hardExercise: hardEx,
        adaptations: context.adaptations,
        available: available,
        recentExerciseIds: context.recentExerciseIds,
      );

      if (replacement != null) {
        return [
          CoachingRecommendation(
            id: 'replace_${a.exerciseId}',
            type: RecommendationType.replacement,
            title: '${hardEx.name} yerine alternatif denemek ister misin?',
            message:
                'Bu harekette surekli zorlandigin goruluyor. "${replacement.name}" senin icin daha uygun olabilir.',
            priority: 1,
            exerciseId: a.exerciseId,
            replacementId: replacement.id,
          ),
        ];
      }
    }

    return [];
  }

  Exercise? _findReplacement({
    required Exercise hardExercise,
    required Map<String, ExerciseAdaptation> adaptations,
    required List<Exercise> available,
    Set<String> recentExerciseIds = const {},
  }) {
    for (final repId in hardExercise.replacementExercises) {
      final candidate = available.firstWhere(
        (e) => e.id == repId,
        orElse: () => available.first,
      );
      if (candidate.id == hardExercise.id) continue;
      if (candidate.equipment == hardExercise.equipment ||
          _canUseEquipment(candidate.equipment, hardExercise.equipment)) {
        return candidate;
      }
    }

    final candidates = available.where((e) =>
        e.id != hardExercise.id &&
        e.category == hardExercise.category &&
        e.movementPattern != hardExercise.movementPattern &&
        e.primaryMuscles
            .any((m) => hardExercise.primaryMuscles.contains(m)) &&
        (e.equipment == hardExercise.equipment ||
            _canUseEquipment(e.equipment, hardExercise.equipment)));

    if (candidates.isEmpty) return null;

    final scored = candidates.map((e) {
      var s = (6 - e.priority).toDouble();
      if (e.isCompound) s += 3;
      final adaptation = adaptations[e.id];
      if (adaptation != null && adaptation.totalUseCount == 0) s += 2;
      if (recentExerciseIds.isNotEmpty && !recentExerciseIds.contains(e.id)) {
        s += 1;
      }
      return (exercise: e, score: s);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.first.exercise;
  }

  static bool _canUseEquipment(
      EquipmentType candidate, EquipmentType original) {
    const flexible = {
      EquipmentType.bodyweight,
      EquipmentType.dumbbell,
      EquipmentType.resistanceBand,
    };
    return flexible.contains(candidate) && flexible.contains(original);
  }
}
```

- [ ] **Step 3: Write the test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';

class _FakeCatalog extends ExerciseCatalog {
  final List<Exercise> exercises;
  _FakeCatalog(this.exercises);

  @override
  List<Exercise> get availableExercises => exercises;

  @override
  Exercise? getById(String id) =>
      exercises.cast<Exercise?>().firstWhere((e) => e?.id == id, orElse: () => null);
}

Exercise _ex(String id, ExerciseCategory cat, MovementPattern pat,
    List<MuscleGroup> muscles, EquipmentType eq, {bool compound = true, int priority = 3, List<String> replacements = const []}) {
  return Exercise(id: id, name: id, description: '', instructions: [],
    category: cat, movementPattern: pat, isCompound: compound,
    priority: priority, primaryMuscles: muscles, secondaryMuscles: [],
    equipment: eq, difficulty: DifficultyLevel.beginner, contraindications: [],
    replacementExercises: replacements,
    images: const ExerciseImages(startPositionUrl: '', midPositionUrl: '', endPositionUrl: ''));
}

void main() {
  late List<Exercise> exercises;
  late _FakeCatalog catalog;

  setUp(() {
    exercises = [
      _ex('ex_legs_001', ExerciseCategory.legs, MovementPattern.squat, [MuscleGroup.quadriceps, MuscleGroup.glutes], EquipmentType.bodyweight, compound: true, priority: 1, replacements: ['ex_legs_004']),
      _ex('ex_legs_004', ExerciseCategory.legs, MovementPattern.lunge, [MuscleGroup.quadriceps, MuscleGroup.glutes], EquipmentType.bodyweight, compound: true, priority: 2),
    ];
    catalog = _FakeCatalog(exercises);
  });

  test('triggers replacement for hard exercise with enough use count', () {
    final adaptations = {
      'ex_legs_001': ExerciseAdaptation(exerciseId: 'ex_legs_001', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 4),
    };
    final ctx = CoachingContext(
      profile: UserProfile(age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner, location: WorkoutLocation.gym, goal: Goal.buildMuscle, sessionDuration: 45, daysPerWeek: 3, activityLevel: ActivityLevel.moderatelyActive, painRegions: []),
      sessions: [], memory: const ProgramMemory(), now: DateTime.now(),
      adaptations: adaptations, completionRate: 0.5, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0, inactivityDays: 0, recentExerciseIds: {},
    );
    final result = ReplacementSignalEvaluator(catalog: catalog).evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.replacementId, 'ex_legs_004');
  });

  test('does not trigger when preferences pending', () {
    final adaptations = {
      'ex_legs_001': ExerciseAdaptation(exerciseId: 'ex_legs_001', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 4),
    };
    final ctx = CoachingContext(
      profile: UserProfile(age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner, location: WorkoutLocation.gym, goal: Goal.buildMuscle, sessionDuration: 45, daysPerWeek: 3, activityLevel: ActivityLevel.moderatelyActive, painRegions: []),
      sessions: [], memory: const ProgramMemory().withReplacement('a', 'b'), now: DateTime.now(),
      adaptations: adaptations, completionRate: 0.5, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0, inactivityDays: 0, recentExerciseIds: {},
    );
    final result = ReplacementSignalEvaluator(catalog: catalog).evaluate(ctx);
    expect(result, isEmpty);
  });
}
```

- [ ] **Step 4: Run test**

```bash
flutter test test/features/program_generation/coaching/evaluators/replacement_evaluator_test.dart
```
Expected: all pass

- [ ] **Step 5: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart test/features/program_generation/coaching/evaluators/replacement_evaluator_test.dart
git commit -m "feat: refactor findReplacements into ReplacementSignalEvaluator with ExerciseCatalog"
```

---

### Task 14: PlateauSignalEvaluator

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart`
- Create: `test/features/program_generation/coaching/evaluators/plateau_evaluator_test.dart`

- [ ] **Step 1: Write the evaluator**

```dart
import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class PlateauSignalEvaluator extends SignalEvaluator {
  const PlateauSignalEvaluator();

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.completionRate < 0.8) return [];
    if (context.completedPrograms < 2) return [];
    if (context.totalAdaptationEvents < 6) return [];
    if (context.hardRatio <= 0.3) return [];
    if (context.levelUpEligible) return [];

    return [
      const CoachingRecommendation(
        id: 'plateau_detected',
        type: RecommendationType.plateau,
        title: 'Ilerlemen yavaslamis olabilir',
        message:
            'Duzenli calisiyorsun ama bazi egzersizlerde hala zorlaniyorsun. Degisiklik yapmayi veya bir recovery haftasi denemeyi dusunebilirsin.',
        priority: 1,
      ),
    ];
  }
}
```

- [ ] **Step 2: Write the test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';

UserProfile _profile() => UserProfile(
  age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner,
  location: WorkoutLocation.gym, goal: Goal.buildMuscle,
  sessionDuration: 45, daysPerWeek: 3,
  activityLevel: ActivityLevel.moderatelyActive, painRegions: [],
);

void main() {
  test('no trigger with low completion', () {
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.7, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0.5, inactivityDays: 0, recentExerciseIds: {},
      completedPrograms: 3, totalAdaptationEvents: 10, levelUpEligible: false,
    );
    final result = const PlateauSignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('no trigger with <6 adaptation events', () {
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.85, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0.5, inactivityDays: 0, recentExerciseIds: {},
      completedPrograms: 3, totalAdaptationEvents: 4, levelUpEligible: false,
    );
    final result = const PlateauSignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('no trigger when levelUp is eligible', () {
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.85, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0.5, inactivityDays: 0, recentExerciseIds: {},
      completedPrograms: 4, totalAdaptationEvents: 10, levelUpEligible: true,
    );
    final result = const PlateauSignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('triggers plateau with all conditions met', () {
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.85, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0.5, inactivityDays: 0, recentExerciseIds: {},
      completedPrograms: 3, totalAdaptationEvents: 10, levelUpEligible: false,
    );
    final result = const PlateauSignalEvaluator().evaluate(ctx);
    expect(result.length, 1);
    expect(result.first.id, 'plateau_detected');
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/evaluators/plateau_evaluator_test.dart
```
Expected: all 4 pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart test/features/program_generation/coaching/evaluators/plateau_evaluator_test.dart
git commit -m "feat: add PlateauSignalEvaluator with adaptation guard"
```

---

### Task 15: VarietySignalEvaluator

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart`
- Create: `test/features/program_generation/coaching/evaluators/variety_evaluator_test.dart`

- [ ] **Step 1: Write the evaluator**

```dart
import '../../../../../../../core/domain/enums.dart';
import '../../../../../exercise_library/domain/models/exercise.dart';
import '../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class VarietySignalEvaluator extends SignalEvaluator {
  const VarietySignalEvaluator();

  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.completedPrograms < 3) return [];

    final highUsageExercises = context.adaptations.entries
        .where((e) => e.value.totalUseCount >= 3)
        .map((e) => e.key)
        .toSet();

    if (highUsageExercises.isEmpty) return [];

    final dominated = <MovementPattern, Set<String>>{};
    for (final id in highUsageExercises) {
      final adaptation = context.adaptations[id]!;
      final dominatedPattern = _dominantPattern(highUsageExercises,
          context.adaptations);
      if (dominatedPattern != null) {
        return [
          CoachingRecommendation(
            id: 'variety_pattern_${dominatedPattern.name}',
            type: RecommendationType.variety,
            title: 'Hareket cesitliligini artir',
            message:
                '${_patternLabel(dominatedPattern)} agirlikli calisiyorsun. Farkli hareket kaliplari eklemek gelisimini destekleyebilir.',
            priority: 0,
          ),
        ];
      }
    }

    return [];
  }

  MovementPattern? _dominantPattern(Set<String> exerciseIds,
      Map<String, ExerciseAdaptation> adaptations) {
    final counts = <MovementPattern, int>{};
    for (final id in exerciseIds) {
      final a = adaptations[id];
      if (a != null && a.totalUseCount >= 3) {
        counts[movementPatternFromId(id)] =
            (counts[movementPatternFromId(id)] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    for (final entry in counts.entries) {
      if (entry.value / total > 0.7) return entry.key;
    }
    return null;
  }

  MovementPattern movementPatternFromId(String id) {
    if (id.contains('chest')) return MovementPattern.push;
    if (id.contains('back') && !id.contains('deadlift')) return MovementPattern.pull;
    if (id.contains('legs') && (id.contains('squat') || id.contains('press'))) return MovementPattern.squat;
    if (id.contains('deadlift') || id.contains('hinge')) return MovementPattern.hinge;
    if (id.contains('lunge')) return MovementPattern.lunge;
    return MovementPattern.push;
  }

  String _patternLabel(MovementPattern p) {
    return p.name;
  }
}
```

- [ ] **Step 2: Write the test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';

UserProfile _profile() => UserProfile(
  age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner,
  location: WorkoutLocation.gym, goal: Goal.buildMuscle,
  sessionDuration: 45, daysPerWeek: 3,
  activityLevel: ActivityLevel.moderatelyActive, painRegions: [],
);

void main() {
  test('no trigger with <3 programs', () {
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.5, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0, inactivityDays: 0, recentExerciseIds: {},
      completedPrograms: 2,
    );
    final result = const VarietySignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });

  test('no trigger without high-usage exercises', () {
    final adaptations = {
      'ex_chest_001': ExerciseAdaptation(exerciseId: 'ex_chest_001', recentDifficulties: [], totalUseCount: 1),
      'ex_back_001': ExerciseAdaptation(exerciseId: 'ex_back_001', recentDifficulties: [], totalUseCount: 2),
    };
    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: adaptations,
      completionRate: 0.5, totalPlannedWorkouts: 0, totalCompletedWorkouts: 0,
      hardRatio: 0, inactivityDays: 0, recentExerciseIds: {},
      completedPrograms: 4,
    );
    final result = const VarietySignalEvaluator().evaluate(ctx);
    expect(result, isEmpty);
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/evaluators/variety_evaluator_test.dart
```
Expected: all pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart test/features/program_generation/coaching/evaluators/variety_evaluator_test.dart
git commit -m "feat: add VarietySignalEvaluator"
```

---

### Task 16: RecommendationAggregator

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart`
- Create: `test/features/program_generation/coaching/aggregator_test.dart`

- [ ] **Step 1: Write the aggregator**

```dart
import '../coaching_recommendation.dart';
import '../models/recommendation_cooldown.dart';
import '../models/recommendation_priority.dart';
import '../models/recommendation_type.dart';
import '../program_memory.dart';

class RecommendationAggregator {
  static const maxRecommendations = 3;

  static final _priorityOrder = <RecommendationType, int>{
    RecommendationType.inactivity: 0,
    RecommendationType.recovery: 1,
    RecommendationType.plateau: 2,
    RecommendationType.progression: 3,
    RecommendationType.replacement: 4,
    RecommendationType.consistency: 5,
    RecommendationType.variety: 6,
  };

  final ProgramMemory memory;

  const RecommendationAggregator({required this.memory});

  List<CoachingRecommendation> aggregate(
      List<CoachingRecommendation> all) {
    var filtered = _filterCooldowns(all);
    filtered = _deduplicate(filtered);
    filtered = _sort(filtered);
    if (filtered.length > maxRecommendations) {
      filtered = filtered.sublist(0, maxRecommendations);
    }
    return filtered;
  }

  List<RecommendationCooldown> cleanExpiredCooldowns() {
    final now = DateTime.now();
    return memory.cooldowns.where((c) => c.isExpired).toList();
  }

  List<CoachingRecommendation> _filterCooldowns(
      List<CoachingRecommendation> recommendations) {
    final now = DateTime.now();
    final activeCooldowns =
        memory.cooldowns.where((c) => !c.isExpired).toList();

    return recommendations.where((r) {
      return !activeCooldowns
          .any((c) => c.matches(r.type, r.targetId));
    }).toList();
  }

  List<CoachingRecommendation> _deduplicate(
      List<CoachingRecommendation> recommendations) {
    final seen = <String, CoachingRecommendation>{};
    for (final r in recommendations) {
      final key = '${r.type.name}_${r.exerciseId ?? ''}';
      if (!seen.containsKey(key) ||
          _priority(r) < _priority(seen[key]!)) {
        seen[key] = r;
      }
    }
    return seen.values.toList();
  }

  List<CoachingRecommendation> _sort(
      List<CoachingRecommendation> recommendations) {
    final sorted = List<CoachingRecommendation>.from(recommendations);
    sorted.sort((a, b) {
      final pa = _priority(a);
      final pb = _priority(b);
      if (pa != pb) return pa.compareTo(pb);
      final ta = _priorityOrder[a.type] ?? 99;
      final tb = _priorityOrder[b.type] ?? 99;
      if (ta != tb) return ta.compareTo(tb);
      return (a.exerciseId ?? '').compareTo(b.exerciseId ?? '');
    });
    return sorted;
  }

  int _priority(CoachingRecommendation r) {
    return r.priority;
  }
}
```

- [ ] **Step 2: Write the test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/coaching_recommendation.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';

CoachingRecommendation _r(String id, RecommendationType type, {int priority = 1, String? exerciseId}) {
  return CoachingRecommendation(id: id, type: type, title: '', message: '', priority: priority, exerciseId: exerciseId);
}

void main() {
  test('caps at 3 recommendations', () {
    final all = [
      _r('a', RecommendationType.recovery, priority: 2),
      _r('b', RecommendationType.progression, priority: 2),
      _r('c', RecommendationType.replacement, priority: 1, exerciseId: 'ex1'),
      _r('d', RecommendationType.consistency, priority: 1),
    ];
    final result = RecommendationAggregator(memory: const ProgramMemory()).aggregate(all);
    expect(result.length, 3);
  });

  test('deduplicates same type + target', () {
    final all = [
      _r('a', RecommendationType.replacement, priority: 2, exerciseId: 'ex1'),
      _r('b', RecommendationType.replacement, priority: 1, exerciseId: 'ex1'),
    ];
    final result = RecommendationAggregator(memory: const ProgramMemory()).aggregate(all);
    expect(result.length, 1);
    expect(result.first.id, 'a');
  });

  test('sorts by priority > type ordinal > targetId', () {
    final all = [
      _r('cons', RecommendationType.consistency, priority: 0),
      _r('repl', RecommendationType.replacement, priority: 1, exerciseId: 'ex1'),
      _r('inact', RecommendationType.inactivity, priority: 2),
      _r('recov', RecommendationType.recovery, priority: 2),
    ];
    final result = RecommendationAggregator(memory: const ProgramMemory()).aggregate(all);
    expect(result.length, 4);
    // inactivity should be first (priority 2 + highest type sort order)
    expect(result[0].type, RecommendationType.inactivity);
    expect(result[1].type, RecommendationType.recovery);
  });

  test('returns empty for empty input', () {
    final result = RecommendationAggregator(memory: const ProgramMemory()).aggregate([]);
    expect(result, isEmpty);
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/aggregator_test.dart
```
Expected: all 4 pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart test/features/program_generation/coaching/aggregator_test.dart
git commit -m "feat: add RecommendationAggregator with dedup/cooldown/sort/cap"
```

---

### Task 17: CoachingEngine

**Files:**
- Create: `lib/features/program_generation/domain/services/coaching/engine/coaching_engine.dart`
- Create: `test/features/program_generation/coaching/engine_integration_test.dart`

- [ ] **Step 1: Write the engine**

```dart
import '../coaching_recommendation.dart';
import '../models/coaching_context.dart';
import '../models/evaluation_result.dart';
import 'recommendation_aggregator.dart';
import 'signal_evaluator.dart';

class CoachingEngine {
  final List<SignalEvaluator> evaluators;
  final RecommendationAggregator aggregator;

  CoachingEngine({
    required this.evaluators,
    required this.aggregator,
  });

  EvaluationResult evaluate(CoachingContext context) {
    final all = <CoachingRecommendation>[];
    for (final evaluator in evaluators) {
      all.addAll(evaluator.evaluate(context));
    }
    final aggregated = aggregator.aggregate(all);
    return EvaluationResult(recommendations: aggregated);
  }
}
```

- [ ] **Step 2: Write integration test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/coaching_engine.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';

UserProfile _profile() => UserProfile(
  age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner,
  location: WorkoutLocation.gym, goal: Goal.buildMuscle,
  sessionDuration: 45, daysPerWeek: 3,
  activityLevel: ActivityLevel.moderatelyActive, painRegions: [],
);

void main() {
  test('engine produces deterministic output', () {
    final evaluators = [
      const InactivitySignalEvaluator(),
      const ConsistencySignalEvaluator(),
      const ProgressionSignalEvaluator(),
      const RecoverySignalEvaluator(),
      const PlateauSignalEvaluator(),
      const VarietySignalEvaluator(),
    ];

    final ctx = CoachingContext(
      profile: _profile(), sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: {},
      completionRate: 0.5, totalPlannedWorkouts: 5, totalCompletedWorkouts: 2,
      hardRatio: 0.2, inactivityDays: 3, recentExerciseIds: {},
      completedPrograms: 2, totalAdaptationEvents: 5,
    );

    final engine = CoachingEngine(
      evaluators: evaluators,
      aggregator: RecommendationAggregator(memory: const ProgramMemory()),
    );

    final r1 = engine.evaluate(ctx).recommendations;
    final r2 = engine.evaluate(ctx).recommendations;

    expect(r1.length, r2.length);
    for (var i = 0; i < r1.length; i++) {
      expect(r1[i].id, r2[i].id);
    }
  });

  test('engine caps at 3 when multiple evaluators trigger', () {
    final evaluators = [
      const InactivitySignalEvaluator(),
      const RecoverySignalEvaluator(),
      const ProgressionSignalEvaluator(),
      const PlateauSignalEvaluator(),
    ];

    final adaptations = {
      'a': ExerciseAdaptation(exerciseId: 'a', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'b': ExerciseAdaptation(exerciseId: 'b', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'c': ExerciseAdaptation(exerciseId: 'c', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'd': ExerciseAdaptation(exerciseId: 'd', recentDifficulties: ['hard', 'hard', 'hard'], totalUseCount: 3),
      'e': ExerciseAdaptation(exerciseId: 'e', recentDifficulties: ['hard', 'hard', 'ok'], totalUseCount: 3),
    };

    final ctx = CoachingContext(
      profile: UserProfile(age: 30, gender: Gender.male, experienceLevel: ExperienceLevel.beginner, location: WorkoutLocation.gym, goal: Goal.buildMuscle, sessionDuration: 45, daysPerWeek: 3, activityLevel: ActivityLevel.moderatelyActive, painRegions: []),
      sessions: [], memory: const ProgramMemory(),
      now: DateTime.now(), adaptations: adaptations,
      completionRate: 0.5, totalPlannedWorkouts: 5, totalCompletedWorkouts: 2,
      hardRatio: 0.6, inactivityDays: 14, recentExerciseIds: {},
      completedPrograms: 3, lastCompletionRate: 0.85, secondLastCompletionRate: 0.85,
      totalAdaptationEvents: 15,
    );

    final engine = CoachingEngine(
      evaluators: evaluators,
      aggregator: RecommendationAggregator(memory: const ProgramMemory()),
    );

    final result = engine.evaluate(ctx);
    expect(result.recommendations.length, lessThanOrEqualTo(3));
  });
}
```

- [ ] **Step 3: Run test**

```bash
flutter test test/features/program_generation/coaching/engine_integration_test.dart
```
Expected: all pass

- [ ] **Step 4: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/engine/coaching_engine.dart test/features/program_generation/coaching/engine_integration_test.dart
git commit -m "feat: add CoachingEngine orchestration layer"
```

---

### Task 18: Deprecate ProgramIntelligence as wrapper

**Files:**
- Modify: `lib/features/program_generation/domain/services/coaching/program_intelligence.dart`
- Create: `test/features/program_generation/coaching/program_intelligence_regression_test.dart`

- [ ] **Step 1: Convert ProgramIntelligence to deprecated wrapper**

Read the current file, then replace its content:

```dart
import '../../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../../../core/domain/enums.dart';
import '../../../../exercise_library/domain/models/exercise.dart';
import '../../../../onboarding/domain/models/user_profile.dart';
import '../models/coaching_context.dart';
import '../coaching_recommendation.dart';
import '../program_memory.dart';
import 'engine/coaching_engine.dart';
import 'engine/evaluators/behavioral/inactivity_evaluator.dart';
import 'engine/evaluators/behavioral/consistency_evaluator.dart';
import 'engine/evaluators/performance/progression_evaluator.dart';
import 'engine/evaluators/performance/recovery_evaluator.dart';
import 'engine/evaluators/performance/replacement_evaluator.dart';
import 'engine/evaluators/performance/plateau_evaluator.dart';
import 'engine/evaluators/performance/variety_evaluator.dart';
import 'engine/recommendation_aggregator.dart';
import 'engine/exercise_catalog.dart';

@Deprecated('Use CoachingEngine directly instead')
class ProgramIntelligence {
  ProgramIntelligence._();

  static List<CoachingRecommendation> evaluate({
    required int completedPrograms,
    required ExperienceLevel currentLevel,
    required double lastCompletionRate,
    required double secondLastCompletionRate,
    required Map<String, ExerciseAdaptation> adaptations,
    required String lastDismissedId,
    required ProgramMemory memory,
    required List<Exercise> availableExercises,
    Set<String> recentExerciseIds = const {},
  }) {
    final profile = UserProfile(
      age: 30,
      gender: Gender.male,
      experienceLevel: currentLevel,
      location: WorkoutLocation.gym,
      goal: Goal.generalHealth,
      sessionDuration: 30,
      daysPerWeek: 3,
      activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );

    final catalog = _ExerciseListCatalog(availableExercises);
    final replacementEvaluator =
        ReplacementSignalEvaluator(catalog: catalog);

    final evaluators = <SignalEvaluator>[
      const InactivitySignalEvaluator(),
      const ConsistencySignalEvaluator(),
      const ProgressionSignalEvaluator(),
      const RecoverySignalEvaluator(),
      replacementEvaluator,
      const PlateauSignalEvaluator(),
      const VarietySignalEvaluator(),
    ];

    final engine = CoachingEngine(
      evaluators: evaluators,
      aggregator: RecommendationAggregator(memory: memory),
    );

    final context = CoachingContext.compute(
      profile: profile,
      activeProgram: null,
      sessions: [],
      memory: memory,
      adaptations: adaptations,
      completedPrograms: completedPrograms,
      lastCompletionRate: lastCompletionRate,
      secondLastCompletionRate: secondLastCompletionRate,
      recentExerciseIds: recentExerciseIds,
    );

    return engine.evaluate(context).recommendations;
  }
}

class _ExerciseListCatalog extends ExerciseCatalog {
  final List<Exercise> _exercises;
  _ExerciseListCatalog(this._exercises);

  @override
  List<Exercise> get availableExercises => _exercises;

  @override
  Exercise? getById(String id) {
    try {
      return _exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/program_generation/domain/services/coaching/program_intelligence.dart test/features/program_generation/coaching/program_intelligence_regression_test.dart
git commit -m "feat: deprecate ProgramIntelligence as CoachingEngine wrapper"
```

---

### Task 19: Update program_notifier.dart to use CoachingEngine

**Files:**
- Modify: `lib/features/program_generation/presentation/viewmodels/program_notifier.dart`

- [ ] **Step 1: Replace coachingRecommendationsProvider**

The provider currently computes signals inline and calls `ProgramIntelligence.evaluate(...)`. Replace with:

```dart
import '../../domain/services/coaching/engine/coaching_engine.dart';
import '../../domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart';
import '../../domain/services/coaching/engine/recommendation_aggregator.dart';
import '../../domain/services/coaching/engine/exercise_catalog.dart';
import '../../domain/services/coaching/models/coaching_context.dart';
```

Then modify the `coachingRecommendationsProvider` function body. The computation of signals (completedPrograms, lastRate, etc.) stays the same. Then at the end, replace the `return ProgramIntelligence.evaluate(...)` call with:

```dart
  final defaultExercises = availableExercises;
  final catalog = _AvailableExerciseCatalog(defaultExercises);
  final replacementEvaluator = ReplacementSignalEvaluator(catalog: catalog);

  final engine = CoachingEngine(
    evaluators: [
      const InactivitySignalEvaluator(),
      const ConsistencySignalEvaluator(),
      const ProgressionSignalEvaluator(),
      const RecoverySignalEvaluator(),
      replacementEvaluator,
      const PlateauSignalEvaluator(),
      const VarietySignalEvaluator(),
    ],
    aggregator: RecommendationAggregator(memory: memory),
  );

  final context = CoachingContext.compute(
    profile: profile,
    activeProgram: activeProgram,
    sessions: allSessions,
    memory: memory,
    adaptations: adaptations,
    completedPrograms: completedPrograms,
    lastCompletionRate: lastRate,
    secondLastCompletionRate: secondLastRate,
    recentExerciseIds: recentIds,
  );

  return engine.evaluate(context).recommendations;
```

Add a private catalog adapter at the bottom of the file:

```dart
class _AvailableExerciseCatalog extends ExerciseCatalog {
  final List<Exercise> _exercises;
  _AvailableExerciseCatalog(this._exercises);

  @override
  List<Exercise> get availableExercises => _exercises;

  @override
  Exercise? getById(String id) {
    try {
      return _exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
```

- [ ] **Step 2: Run flutter analyze**

```bash
flutter analyze lib/features/program_generation/presentation/viewmodels/program_notifier.dart
```
Expected: no errors

- [ ] **Step 3: Commit**

```bash
git add lib/features/program_generation/presentation/viewmodels/program_notifier.dart
git commit -m "feat: migrate program_notifier to CoachingEngine"
```

---

### Task 20: Final validation

**Files:** none — run commands

- [ ] **Step 1: Run full flutter analyze**

```bash
flutter analyze
```
Expected: 0 errors (info/warnings from pre-existing code are acceptable)

- [ ] **Step 2: Run all program_generation tests**

```bash
flutter test test/features/program_generation/
```
Expected: all pass

- [ ] **Step 3: Run all new coaching tests**

```bash
flutter test test/features/program_generation/coaching/
```
Expected: all pass

- [ ] **Step 4: Verify existing engine tests still pass**

```bash
flutter test test/features/program_generation/engine_verification_test.dart
```
Expected: all 21 pass

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "feat: Phase 3c — Unified Deterministic Coaching Engine complete"
```
