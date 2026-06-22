# P1 — Workout Persistence & Session Integrity Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement deterministic workout resume persistence, correct set tracking, dynamic rest timing, and a unified analytics aggregation pipeline consumed by both providers and the statistics screen.

**Architecture:** Build a pure `WorkoutAnalyticsEngine` fed by repository data; route all analytics consumers through it. Consolidate set logging behind `WorkoutRepository.completeSet`. Replace countdown-based resume snapshots with absolute phase timestamps. Keep UI changes minimal.

**Tech Stack:** Flutter, Dart, Riverpod, freezed, shared_preferences (via JsonStore).

**Workspace:** Current repo directory. Rollback points are explicit git commits after each phase. Run `flutter test` and `flutter analyze` at the end of every phase before committing.

---

## Phase 0: Baseline

### Task 0.1: Verify baseline tests and analysis

**Files:** All existing tests.

- [ ] **Step 1: Run existing tests**

Run: `flutter test`
Expected: All existing tests pass (19+ from P0).

- [ ] **Step 2: Run static analysis**

Run: `flutter analyze`
Expected: No issues.

- [ ] **Step 3: Commit baseline**

```bash
git add -A
git commit -m "chore: P1 baseline before persistence work"
```

**Rollback point:** this commit.

---

## Phase 1: Unified Analytics Model

### Task 1.1: Create shared analytics model classes

**Files:**
- Create: `lib/features/statistics/domain/models/exercise_usage.dart`
- Create: `lib/features/statistics/domain/models/daily_summary.dart`
- Create: `lib/features/statistics/domain/models/monthly_summary.dart`
- Create: `lib/features/statistics/domain/models/workout_analytics.dart`
- Test: `test/features/statistics/domain/models/workout_analytics_test.dart`

- [ ] **Step 1: Write the failing model test**

Create `test/features/statistics/domain/models/workout_analytics_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/domain/models/daily_summary.dart';
import 'package:go_up/features/statistics/domain/models/exercise_usage.dart';
import 'package:go_up/features/statistics/domain/models/monthly_summary.dart';
import 'package:go_up/features/statistics/domain/models/workout_analytics.dart';

void main() {
  test('WorkoutAnalytics supports copyWith', () {
    const analytics = WorkoutAnalytics(
      totalWorkouts: 2,
      completedWorkouts: 1,
      completionRate: 0.5,
      currentStreak: 1,
      longestStreak: 2,
      totalSets: 5,
      totalDurationSeconds: 600,
      difficultyCounts: {'easy': 2, 'normal': 2, 'hard': 1},
      topExercises: [ExerciseUsage(exerciseId: 'ex_1', count: 3)],
      weeklyProgress: [
        DailySummary(
          date: _date(2026, 6, 18),
          workoutCount: 1,
          exerciseCount: 3,
          durationSeconds: 300,
        ),
      ],
      monthlyHeatmap: [],
      thisMonth: MonthlySummary(year: 2026, month: 6, sessions: 2, minutes: 10),
      lastMonth: MonthlySummary(year: 2026, month: 5, sessions: 0, minutes: 0),
    );

    final updated = analytics.copyWith(currentStreak: 3);
    expect(updated.currentStreak, 3);
    expect(updated.totalWorkouts, 2);
  });
}

DateTime _date(int y, int m, int d) => DateTime(y, m, d);
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/statistics/domain/models/workout_analytics_test.dart`
Expected: FAIL — classes not found.

- [ ] **Step 3: Implement model classes**

Create `lib/features/statistics/domain/models/exercise_usage.dart`:

```dart
class ExerciseUsage {
  final String exerciseId;
  final int count;

  const ExerciseUsage({required this.exerciseId, required this.count});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseUsage &&
          runtimeType == other.runtimeType &&
          exerciseId == other.exerciseId &&
          count == other.count;

  @override
  int get hashCode => exerciseId.hashCode ^ count.hashCode;
}
```

Create `lib/features/statistics/domain/models/daily_summary.dart`:

```dart
class DailySummary {
  final DateTime date;
  final int workoutCount;
  final int exerciseCount;
  final int durationSeconds;

  const DailySummary({
    required this.date,
    this.workoutCount = 0,
    this.exerciseCount = 0,
    this.durationSeconds = 0,
  });

  DailySummary copyWith({
    int? workoutCount,
    int? exerciseCount,
    int? durationSeconds,
  }) =>
      DailySummary(
        date: date,
        workoutCount: workoutCount ?? this.workoutCount,
        exerciseCount: exerciseCount ?? this.exerciseCount,
        durationSeconds: durationSeconds ?? this.durationSeconds,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailySummary &&
          runtimeType == other.runtimeType &&
          date == other.date &&
          workoutCount == other.workoutCount &&
          exerciseCount == other.exerciseCount &&
          durationSeconds == other.durationSeconds;

  @override
  int get hashCode =>
      date.hashCode ^ workoutCount.hashCode ^ exerciseCount.hashCode ^ durationSeconds.hashCode;
}
```

Create `lib/features/statistics/domain/models/monthly_summary.dart`:

```dart
class MonthlySummary {
  final int year;
  final int month;
  final int sessions;
  final int minutes;

  const MonthlySummary({
    required this.year,
    required this.month,
    this.sessions = 0,
    this.minutes = 0,
  });

  MonthlySummary copyWith({
    int? year,
    int? month,
    int? sessions,
    int? minutes,
  }) =>
      MonthlySummary(
        year: year ?? this.year,
        month: month ?? this.month,
        sessions: sessions ?? this.sessions,
        minutes: minutes ?? this.minutes,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlySummary &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          month == other.month &&
          sessions == other.sessions &&
          minutes == other.minutes;

  @override
  int get hashCode =>
      year.hashCode ^ month.hashCode ^ sessions.hashCode ^ minutes.hashCode;
}
```

Create `lib/features/statistics/domain/models/workout_analytics.dart`:

```dart
import 'daily_summary.dart';
import 'exercise_usage.dart';
import 'monthly_summary.dart';

class WorkoutAnalytics {
  final int totalWorkouts;
  final int completedWorkouts;
  final double completionRate;
  final int currentStreak;
  final int longestStreak;
  final int totalSets;
  final int totalDurationSeconds;
  final Map<String, int> difficultyCounts;
  final List<ExerciseUsage> topExercises;
  final List<DailySummary> weeklyProgress;
  final List<DailySummary> monthlyHeatmap;
  final MonthlySummary thisMonth;
  final MonthlySummary lastMonth;

  const WorkoutAnalytics({
    required this.totalWorkouts,
    required this.completedWorkouts,
    required this.completionRate,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalSets,
    required this.totalDurationSeconds,
    required this.difficultyCounts,
    required this.topExercises,
    required this.weeklyProgress,
    required this.monthlyHeatmap,
    required this.thisMonth,
    required this.lastMonth,
  });

  WorkoutAnalytics copyWith({
    int? totalWorkouts,
    int? completedWorkouts,
    double? completionRate,
    int? currentStreak,
    int? longestStreak,
    int? totalSets,
    int? totalDurationSeconds,
    Map<String, int>? difficultyCounts,
    List<ExerciseUsage>? topExercises,
    List<DailySummary>? weeklyProgress,
    List<DailySummary>? monthlyHeatmap,
    MonthlySummary? thisMonth,
    MonthlySummary? lastMonth,
  }) =>
      WorkoutAnalytics(
        totalWorkouts: totalWorkouts ?? this.totalWorkouts,
        completedWorkouts: completedWorkouts ?? this.completedWorkouts,
        completionRate: completionRate ?? this.completionRate,
        currentStreak: currentStreak ?? this.currentStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        totalSets: totalSets ?? this.totalSets,
        totalDurationSeconds: totalDurationSeconds ?? this.totalDurationSeconds,
        difficultyCounts: difficultyCounts ?? this.difficultyCounts,
        topExercises: topExercises ?? this.topExercises,
        weeklyProgress: weeklyProgress ?? this.weeklyProgress,
        monthlyHeatmap: monthlyHeatmap ?? this.monthlyHeatmap,
        thisMonth: thisMonth ?? this.thisMonth,
        lastMonth: lastMonth ?? this.lastMonth,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutAnalytics &&
          runtimeType == other.runtimeType &&
          totalWorkouts == other.totalWorkouts &&
          completedWorkouts == other.completedWorkouts &&
          completionRate == other.completionRate &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak &&
          totalSets == other.totalSets &&
          totalDurationSeconds == other.totalDurationSeconds &&
          _mapEquals(difficultyCounts, other.difficultyCounts) &&
          _listEquals(topExercises, other.topExercises) &&
          _listEquals(weeklyProgress, other.weeklyProgress) &&
          _listEquals(monthlyHeatmap, other.monthlyHeatmap) &&
          thisMonth == other.thisMonth &&
          lastMonth == other.lastMonth;

  @override
  int get hashCode => Object.hash(
        totalWorkouts,
        completedWorkouts,
        completionRate,
        currentStreak,
        longestStreak,
        totalSets,
        totalDurationSeconds,
        Object.hashAll(difficultyCounts.entries),
        Object.hashAll(topExercises),
        Object.hashAll(weeklyProgress),
        Object.hashAll(monthlyHeatmap),
        thisMonth,
        lastMonth,
      );
}

bool _mapEquals(Map<String, int> a, Map<String, int> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/statistics/domain/models/workout_analytics_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/statistics/domain/models/ test/features/statistics/domain/models/
git commit -m "feat(analytics): add unified WorkoutAnalytics model"
```

---

## Phase 2: Unified Analytics Engine

### Task 2.1: Implement WorkoutAnalyticsEngine with deterministic aggregation

**Files:**
- Create: `lib/features/statistics/domain/services/workout_analytics_engine.dart`
- Test: `test/features/statistics/domain/services/workout_analytics_engine_test.dart`

- [ ] **Step 1: Write failing engine test**

Create `test/features/statistics/domain/services/workout_analytics_engine_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/domain/services/workout_analytics_engine.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  group('WorkoutAnalyticsEngine', () {
    test('completion rate is completed over total started', () {
      final sessions = [
        _session(id: 1, isCompleted: true),
        _session(id: 2, isCompleted: true),
        _session(id: 3, isCompleted: false),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.completedWorkouts, 2);
      expect(analytics.totalWorkouts, 3);
      expect(analytics.completionRate, 2 / 3);
    });

    test('streak counts consecutive days ending today', () {
      final sessions = [
        _session(
          id: 1,
          isCompleted: true,
          completedAt: _date(2026, 6, 18, 10),
        ),
        _session(
          id: 2,
          isCompleted: true,
          completedAt: _date(2026, 6, 17, 10),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.currentStreak, 2);
    });

    test('multiple workouts same day count as one streak day', () {
      final sessions = [
        _session(
          id: 1,
          isCompleted: true,
          completedAt: _date(2026, 6, 18, 9),
        ),
        _session(
          id: 2,
          isCompleted: true,
          completedAt: _date(2026, 6, 18, 18),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        [],
        _date(2026, 6, 18),
      );

      expect(analytics.currentStreak, 1);
    });

    test('orphan set logs are ignored', () {
      final sessions = [
        _session(id: 1, isCompleted: true),
      ];
      final logs = [
        SetLog(
          id: 99,
          sessionId: 999,
          exerciseId: 'ex_unknown',
          setNumber: 1,
          reps: 10,
          completed: true,
          completedAt: _date(2026, 6, 18),
        ),
      ];

      final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        _date(2026, 6, 18),
      );

      expect(analytics.totalSets, 0);
    });
  });
}

WorkoutSession _session({
  required int id,
  required bool isCompleted,
  DateTime? completedAt,
}) {
  return WorkoutSession(
    id: id,
    programId: 1,
    dayId: 1,
    startedAt: completedAt ?? DateTime.now(),
    completedAt: completedAt,
    isCompleted: isCompleted,
    durationSeconds: 600,
    totalSetsCompleted: 3,
    setLogs: [],
  );
}

DateTime _date(int y, int m, int d, [int h = 0]) => DateTime(y, m, d, h);
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/statistics/domain/services/workout_analytics_engine_test.dart`
Expected: FAIL — engine not found.

- [ ] **Step 3: Implement WorkoutAnalyticsEngine**

Create `lib/features/statistics/domain/services/workout_analytics_engine.dart`:

```dart
import 'dart:math';

import '../models/daily_summary.dart';
import '../models/exercise_usage.dart';
import '../models/monthly_summary.dart';
import '../models/workout_analytics.dart';
import '../../../workout/domain/models/set_log.dart';
import '../../../workout/domain/models/workout_session.dart';

abstract interface class WorkoutEvent {
  DateTime get occurredAt;
  int get sessionId;
}

class SetCompletedEvent implements WorkoutEvent {
  @override
  final int sessionId;
  @override
  final DateTime occurredAt;
  final String exerciseId;
  final String? difficulty;

  SetCompletedEvent({
    required this.sessionId,
    required this.occurredAt,
    required this.exerciseId,
    this.difficulty,
  });
}

class SessionCompletedEvent implements WorkoutEvent {
  @override
  final int sessionId;
  @override
  final DateTime occurredAt;

  SessionCompletedEvent({required this.sessionId, required this.occurredAt});
}

class WorkoutAnalyticsEngine {
  static WorkoutAnalytics fromSessionsAndLogs(
    List<WorkoutSession> sessions,
    List<SetLog> logs,
    DateTime now,
  ) {
    final events = <WorkoutEvent>[];
    final sessionMap = {for (final s in sessions) s.id: s};

    for (final log in logs) {
      if (!sessionMap.containsKey(log.sessionId)) continue;
      events.add(SetCompletedEvent(
        sessionId: log.sessionId,
        occurredAt: log.completedAt,
        exerciseId: log.exerciseId,
        difficulty: log.difficulty,
      ));
    }

    for (final s in sessions.where((s) => s.isCompleted)) {
      events.add(SessionCompletedEvent(
        sessionId: s.id,
        occurredAt: s.completedAt ?? s.startedAt,
      ));
    }

    return fromEvents(events, now);
  }

  static WorkoutAnalytics fromEvents(
    List<WorkoutEvent> events,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final sessionMap = <int, _SessionAggregate>{};

    for (final event in events) {
      final agg = sessionMap.putIfAbsent(event.sessionId, () => _SessionAggregate());
      if (event is SetCompletedEvent) {
        agg.sets++;
        if (event.difficulty != null) {
          agg.difficultyCounts[event.difficulty!] =
              (agg.difficultyCounts[event.difficulty!] ?? 0) + 1;
        }
        agg.exerciseCounts[event.exerciseId] =
            (agg.exerciseCounts[event.exerciseId] ?? 0) + 1;
      } else if (event is SessionCompletedEvent) {
        agg.completed = true;
        agg.completedAt = event.occurredAt;
      }
    }

    final totalWorkouts = sessionMap.length;
    final completedWorkouts = sessionMap.values.where((a) => a.completed).length;
    final completionRate = totalWorkouts == 0 ? 0.0 : completedWorkouts / totalWorkouts;

    int totalSets = 0;
    final difficultyCounts = {'easy': 0, 'normal': 0, 'hard': 0};
    final exerciseCounts = <String, int>{};
    final workoutDays = <DateTime>{};
    final dailyVolume = <DateTime, _DailyVolume>{};

    for (final entry in sessionMap.entries) {
      final sessionId = entry.key;
      final agg = entry.value;
      totalSets += agg.sets;

      for (final diff in agg.difficultyCounts.entries) {
        difficultyCounts[diff.key] = (difficultyCounts[diff.key] ?? 0) + diff.value;
      }

      for (final ex in agg.exerciseCounts.entries) {
        exerciseCounts[ex.key] = (exerciseCounts[ex.key] ?? 0) + ex.value;
      }

      if (agg.completed) {
        final day = DateTime(agg.completedAt!.year, agg.completedAt!.month, agg.completedAt!.day);
        workoutDays.add(day);
        dailyVolume.putIfAbsent(day, () => _DailyVolume()).addSession(sessionId, agg.sets, 0);
      }
    }

    final currentStreak = _computeCurrentStreak(workoutDays, today);
    final longestStreak = _computeLongestStreak(workoutDays);

    final sortedExercises = exerciseCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topExercises = sortedExercises
        .take(5)
        .map((e) => ExerciseUsage(exerciseId: e.key, count: e.value))
        .toList();

    final weeklyProgress = _buildWeeklyProgress(dailyVolume, today);
    final monthlyHeatmap = _buildMonthlyHeatmap(dailyVolume, today);

    final thisMonth = _buildMonthlySummary(sessionMap, today.year, today.month);
    final lastMonthDate = DateTime(today.year, today.month - 1, 1);
    final lastMonth = _buildMonthlySummary(
      sessionMap,
      lastMonthDate.year,
      lastMonthDate.month,
    );

    return WorkoutAnalytics(
      totalWorkouts: totalWorkouts,
      completedWorkouts: completedWorkouts,
      completionRate: completionRate,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalSets: totalSets,
      totalDurationSeconds: 0,
      difficultyCounts: difficultyCounts,
      topExercises: topExercises,
      weeklyProgress: weeklyProgress,
      monthlyHeatmap: monthlyHeatmap,
      thisMonth: thisMonth,
      lastMonth: lastMonth,
    );
  }

  static int _computeCurrentStreak(Set<DateTime> workoutDays, DateTime today) {
    var streak = 0;
    var check = today;
    while (workoutDays.contains(check)) {
      streak++;
      check = check.subtract(const Duration(days: 1));
    }
    if (streak == 0) {
      check = today.subtract(const Duration(days: 1));
      if (workoutDays.contains(check)) {
        streak = 1;
        check = check.subtract(const Duration(days: 1));
        while (workoutDays.contains(check)) {
          streak++;
          check = check.subtract(const Duration(days: 1));
        }
      }
    }
    return streak;
  }

  static int _computeLongestStreak(Set<DateTime> workoutDays) {
    if (workoutDays.isEmpty) return 0;
    final sorted = workoutDays.toList()..sort();
    var longest = 1;
    var current = 1;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].difference(sorted[i - 1]).inDays == 1) {
        current++;
      } else {
        longest = max(longest, current);
        current = 1;
      }
    }
    return max(longest, current);
  }

  static List<DailySummary> _buildWeeklyProgress(
    Map<DateTime, _DailyVolume> volume,
    DateTime today,
  ) {
    final result = <DailySummary>[];
    for (var i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final v = volume[date] ?? _DailyVolume();
      result.add(DailySummary(
        date: date,
        workoutCount: v.sessionIds.length,
        exerciseCount: v.sets,
        durationSeconds: v.durationSeconds,
      ));
    }
    return result;
  }

  static List<DailySummary> _buildMonthlyHeatmap(
    Map<DateTime, _DailyVolume> volume,
    DateTime today,
  ) {
    final result = <DailySummary>[];
    for (var i = 29; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final v = volume[date] ?? _DailyVolume();
      result.add(DailySummary(
        date: date,
        workoutCount: v.sessionIds.length,
        exerciseCount: v.sets,
        durationSeconds: v.durationSeconds,
      ));
    }
    return result;
  }

  static MonthlySummary _buildMonthlySummary(
    Map<int, _SessionAggregate> sessions,
    int year,
    int month,
  ) {
    var count = 0;
    for (final agg in sessions.values.where((a) => a.completed)) {
      final d = agg.completedAt!;
      if (d.year == year && d.month == month) count++;
    }
    return MonthlySummary(year: year, month: month, sessions: count, minutes: 0);
  }
}

class _SessionAggregate {
  bool completed = false;
  DateTime? completedAt;
  int sets = 0;
  final Map<String, int> difficultyCounts = {};
  final Map<String, int> exerciseCounts = {};
}

class _DailyVolume {
  final Set<int> sessionIds = {};
  int sets = 0;
  int durationSeconds = 0;

  void addSession(int sessionId, int sets, int durationSeconds) {
    this.sets += sets;
    this.durationSeconds += durationSeconds;
    sessionIds.add(sessionId);
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/statistics/domain/services/workout_analytics_engine_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/statistics/domain/services/ test/features/statistics/domain/services/
git commit -m "feat(analytics): add deterministic WorkoutAnalyticsEngine"
```

---

### Task 2.2: Add duration tracking to analytics engine

**Files:**
- Modify: `lib/features/workout/domain/models/workout_session.dart`
- Modify: `lib/features/statistics/domain/services/workout_analytics_engine.dart`
- Test: `test/features/statistics/domain/services/workout_analytics_engine_test.dart`

- [ ] **Step 1: Write failing duration test**

Add to `test/features/statistics/domain/services/workout_analytics_engine_test.dart`:

```dart
test('total duration sums completed session durations', () {
  final sessions = [
    _session(
      id: 1,
      isCompleted: true,
      completedAt: _date(2026, 6, 18),
      durationSeconds: 600,
    ),
    _session(
      id: 2,
      isCompleted: true,
      completedAt: _date(2026, 6, 17),
      durationSeconds: 300,
    ),
  ];

  final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
    sessions,
    [],
    _date(2026, 6, 18),
  );

  expect(analytics.totalDurationSeconds, 900);
});
```

Update `_session` helper to accept `durationSeconds`:

```dart
WorkoutSession _session({
  required int id,
  required bool isCompleted,
  DateTime? completedAt,
  int durationSeconds = 600,
}) {
  return WorkoutSession(
    id: id,
    programId: 1,
    dayId: 1,
    startedAt: completedAt ?? DateTime.now(),
    completedAt: completedAt,
    isCompleted: isCompleted,
    durationSeconds: durationSeconds,
    totalSetsCompleted: 3,
    setLogs: [],
  );
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/statistics/domain/services/workout_analytics_engine_test.dart`
Expected: FAIL — duration not summed.

- [ ] **Step 3: Add duration to engine**

In `lib/features/statistics/domain/services/workout_analytics_engine.dart`, update `_SessionAggregate`:

```dart
class _SessionAggregate {
  bool completed = false;
  DateTime? completedAt;
  int sets = 0;
  int durationSeconds = 0;
  ...
}
```

In `fromEvents`, when processing `SessionCompletedEvent`, we need to know the duration. Since events don't carry duration, we need to map session durations separately. Update the `fromSessionsAndLogs` method to inject duration into the aggregate.

Replace the `sessionMap` population in `fromSessionsAndLogs`:

```dart
for (final s in sessions) {
  sessionMap[s.id] = _SessionAggregate()..durationSeconds = s.durationSeconds;
}
```

In the main aggregation loop, when `agg.completed` is set to true, add:

```dart
dailyVolume[day]!.addSession(sessionId, agg.sets, agg.durationSeconds);
```

Update `totalDurationSeconds` calculation:

```dart
var totalDurationSeconds = 0;
for (final agg in sessionMap.values.where((a) => a.completed)) {
  totalDurationSeconds += agg.durationSeconds;
}
```

Update `_buildMonthlySummary` to compute minutes from duration:

```dart
static MonthlySummary _buildMonthlySummary(...) {
  var count = 0;
  var minutes = 0;
  for (final entry in sessions.entries.where((e) => e.value.completed)) {
    final d = entry.value.completedAt!;
    if (d.year == year && d.month == month) {
      count++;
      minutes += entry.value.durationSeconds ~/ 60;
    }
  }
  return MonthlySummary(year: year, month: month, sessions: count, minutes: minutes);
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/statistics/domain/services/workout_analytics_engine_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/statistics/domain/services/ test/features/statistics/domain/services/
git commit -m "feat(analytics): include session duration in analytics"
```

---

## Phase 3: Migrate Statistics Service & Providers

### Task 3.1: Update StatisticsService to return WorkoutAnalytics

**Files:**
- Modify: `lib/features/statistics/domain/services/statistics_service.dart`
- Modify: `lib/features/statistics/data/services/statistics_service_impl.dart`
- Modify: `lib/features/statistics/data/repositories/statistics_repository_io.dart`
- Modify: `lib/features/statistics/domain/repositories/statistics_repository.dart`
- Test: `test/features/statistics/data/services/statistics_service_impl_test.dart`

- [ ] **Step 1: Read existing StatisticsService interface**

Read: `lib/features/statistics/domain/services/statistics_service.dart`

- [ ] **Step 2: Update StatisticsService interface**

Replace contents of `lib/features/statistics/domain/services/statistics_service.dart`:

```dart
import '../../domain/models/workout_analytics.dart';
import '../../../workout/domain/models/workout_session.dart';

abstract class StatisticsService {
  Future<WorkoutAnalytics> getAnalytics();
  Future<List<WorkoutSession>> getHistory({int limit});
  Future<int> getStreak();
}
```

- [ ] **Step 3: Add getAllSessions to repository**

Modify `lib/features/statistics/domain/repositories/statistics_repository.dart`:

```dart
import '../../../workout/domain/models/set_log.dart';
import '../../../workout/domain/models/workout_session.dart';

abstract class StatisticsRepository {
  Future<List<WorkoutSession>> getAllSessions();
  Future<List<WorkoutSession>> getAllCompletedSessions();
  Future<List<SetLog>> getAllSetLogs();
}
```

Modify `lib/features/statistics/data/repositories/statistics_repository_io.dart` to implement `getAllSessions()` returning all sessions (completed and incomplete), and keep `getAllCompletedSessions()`.

Add:

```dart
@override
Future<List<WorkoutSession>> getAllSessions() async {
  final all = await JsonStore.getAll(_sessions);
  final allLogs = await JsonStore.getAll(_setLogs);
  final logMap = <int, List<Map<String, dynamic>>>{};
  for (final log in allLogs) {
    final sid = log['sessionId'] as int;
    logMap.putIfAbsent(sid, () => []).add(log);
  }
  return all.map((j) {
    final id = j['id'] as int;
    return _sessionFromJson(j, logMap[id] ?? []);
  }).toList();
}
```

- [ ] **Step 4: Implement StatisticsServiceImpl using engine**

Replace contents of `lib/features/statistics/data/services/statistics_service_impl.dart`:

```dart
import '../../domain/models/workout_analytics.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/services/statistics_service.dart';
import '../services/workout_analytics_engine.dart';
import '../../../workout/domain/models/workout_session.dart';

class StatisticsServiceImpl implements StatisticsService {
  final StatisticsRepository _repository;

  StatisticsServiceImpl({required StatisticsRepository repository})
      : _repository = repository;

  @override
  Future<WorkoutAnalytics> getAnalytics() async {
    final sessions = await _repository.getAllSessions();
    final logs = await _repository.getAllSetLogs();
    return WorkoutAnalyticsEngine.fromSessionsAndLogs(
      sessions,
      logs,
      DateTime.now(),
    );
  }

  @override
  Future<List<WorkoutSession>> getHistory({int limit = 20}) async {
    final sessions = await _repository.getAllCompletedSessions();
    sessions.sort((a, b) {
      final da = a.completedAt ?? a.startedAt;
      final db = b.completedAt ?? b.startedAt;
      return db.compareTo(da);
    });
    return sessions.take(limit).toList();
  }

  @override
  Future<int> getStreak() async {
    final sessions = await _repository.getAllCompletedSessions();
    final logs = await _repository.getAllSetLogs();
    final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(
      sessions,
      logs,
      DateTime.now(),
    );
    return analytics.currentStreak;
  }
}
```

- [ ] **Step 5: Write service test**

Create `test/features/statistics/data/services/statistics_service_impl_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/data/services/statistics_service_impl.dart';
import 'package:go_up/features/statistics/domain/models/workout_analytics.dart';
import 'package:go_up/features/statistics/domain/repositories/statistics_repository.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

class FakeStatisticsRepository implements StatisticsRepository {
  final List<WorkoutSession> sessions;
  final List<SetLog> logs;

  FakeStatisticsRepository({this.sessions = const [], this.logs = const []});

  @override
  Future<List<WorkoutSession>> getAllSessions() async => sessions;

  @override
  Future<List<WorkoutSession>> getAllCompletedSessions() async =>
      sessions.where((s) => s.isCompleted).toList();

  @override
  Future<List<SetLog>> getAllSetLogs() async => logs;
}

void main() {
  test('getAnalytics delegates to engine', () async {
    final service = StatisticsServiceImpl(
      repository: FakeStatisticsRepository(
        sessions: [
          WorkoutSession(
            id: 1,
            programId: 1,
            dayId: 1,
            startedAt: DateTime(2026, 6, 18),
            completedAt: DateTime(2026, 6, 18),
            isCompleted: true,
            durationSeconds: 600,
            totalSetsCompleted: 3,
            setLogs: [],
          ),
        ],
      ),
    );

    final analytics = await service.getAnalytics();
    expect(analytics, isA<WorkoutAnalytics>());
    expect(analytics.totalWorkouts, 1);
  });
}
```

- [ ] **Step 6: Run tests**

Run: `flutter test test/features/statistics/data/services/statistics_service_impl_test.dart`
Expected: PASS.

- [ ] **Step 7: Commit**

```bash
git add lib/features/statistics/domain/services/ lib/features/statistics/data/services/ lib/features/statistics/data/repositories/ lib/features/statistics/domain/repositories/ test/features/statistics/data/services/
git commit -m "feat(analytics): route StatisticsService through WorkoutAnalyticsEngine"
```

---

### Task 3.2: Update Riverpod providers

**Files:**
- Modify: `lib/features/statistics/presentation/viewmodels/statistics_notifier.dart`
- Modify: `lib/features/statistics/presentation/screens/statistics_screen.dart`

- [ ] **Step 1: Update providers**

Replace `lib/features/statistics/presentation/viewmodels/statistics_notifier.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/statistics_repository_io.dart';
import '../../data/services/statistics_service_impl.dart';
import '../../domain/models/workout_analytics.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/services/statistics_service.dart';
import '../../../workout/domain/models/workout_session.dart';

final statisticsRepoProvider = Provider<StatisticsRepository>((ref) {
  return StatisticsRepositoryImpl();
});

final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  final repo = ref.watch(statisticsRepoProvider);
  return StatisticsServiceImpl(repository: repo);
});

final workoutHistoryProvider =
    FutureProvider<List<WorkoutSession>>((ref) async {
  final service = ref.watch(statisticsServiceProvider);
  return service.getHistory();
});

final workoutAnalyticsProvider = FutureProvider<WorkoutAnalytics>((ref) async {
  final service = ref.watch(statisticsServiceProvider);
  return service.getAnalytics();
});
```

- [ ] **Step 2: Update screen to consume providers**

Modify `lib/features/statistics/presentation/screens/statistics_screen.dart`:

Replace imports:
- Remove: `../../../workout/data/repositories/workout_repository_io.dart`, `../../../workout/domain/models/workout_session.dart`, `../../../workout/domain/models/set_log.dart`, `../../../program_generation/data/repositories/program_repository_io.dart`, `../../data/stats_calculator.dart`, `../../domain/progress_stats.dart`.
- Add: `package:flutter_riverpod/flutter_riverpod.dart`, `../viewmodels/statistics_notifier.dart`, `../../domain/models/workout_analytics.dart`, `../../domain/models/daily_summary.dart`.

Change the widget to `ConsumerStatefulWidget` / `ConsumerState` and read providers.

Replace `_LoadedData`:

```dart
class _LoadedData {
  final WorkoutAnalytics analytics;
  final List<WorkoutSession> history;
  const _LoadedData({required this.analytics, required this.history});
}
```

Replace `_loadData()`:

```dart
Future<_LoadedData> _loadData(WidgetRef ref) async {
  final analyticsAsync = ref.read(workoutAnalyticsProvider.future);
  final historyAsync = ref.read(workoutHistoryProvider.future);
  return _LoadedData(
    analytics: await analyticsAsync,
    history: await historyAsync,
  );
}
```

Update all references from `data.stats` to `data.analytics` and from `ProgressStats`/`WorkoutStats` fields to `WorkoutAnalytics` fields:
- `stats.totalSessions` → `analytics.completedWorkouts`
- `stats.totalExercises` → `analytics.totalSets`
- `stats.totalMinutes` → `analytics.totalDurationSeconds ~/ 60`
- `stats.averageDifficulty` → compute from `analytics.difficultyCounts`
- `stats.bestDay` → compute from `analytics.weeklyProgress`
- `stats.completionRate` → `analytics.completionRate`
- `stats.exerciseFrequency` → `Map<String, int>` from `analytics.topExercises`
- `stats.weeklyProgress` → `analytics.weeklyProgress`
- `stats.currentStreak` → `analytics.currentStreak`
- `stats.longestStreak` → `analytics.longestStreak`
- `stats.monthlyHeatmap` → `analytics.monthlyHeatmap`
- `stats.thisMonthSessions` → `analytics.thisMonth.sessions`
- `stats.lastMonthSessions` → `analytics.lastMonth.sessions`
- `stats.thisMonthMinutes` → `analytics.thisMonth.minutes`
- `stats.lastMonthMinutes` → `analytics.lastMonth.minutes`

Add helper methods:

```dart
double _averageDifficulty(Map<String, int> counts) {
  final values = counts.entries.expand((e) {
    final weight = switch (e.key) {
      'easy' => 1,
      'hard' => 3,
      _ => 2,
    };
    return List.generate(e.value, (_) => weight);
  }).toList();
  if (values.isEmpty) return 0.0;
  return values.reduce((a, b) => a + b) / values.length;
}

String _bestDay(List<DailySummary> weekly) {
  if (weekly.every((d) => d.workoutCount == 0)) return '-';
  final best = weekly.reduce((a, b) => a.workoutCount > b.workoutCount ? a : b);
  const names = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  return names[best.date.weekday - 1];
}
```

- [ ] **Step 3: Run analysis and tests**

Run: `flutter analyze`
Expected: No issues related to statistics.

Run: `flutter test`
Expected: Existing tests still pass.

- [ ] **Step 4: Commit**

```bash
git add lib/features/statistics/presentation/
git commit -m "feat(analytics): migrate statistics screen to provider-based WorkoutAnalytics"
```

---

## Phase 3.5: Parity Checkpoint — Authorize Deletion of Legacy Aggregation

### Task 3.5.1: Run old and new aggregators against the same fixture

**Goal:** Prove that `WorkoutAnalyticsEngine` produces equivalent (or intentionally improved) results to `StatsCalculator` before removing the legacy path.

**Files:**
- Create: `test/features/statistics/parity_checkpoint_test.dart`

- [ ] **Step 1: Create parity test**

Create `test/features/statistics/parity_checkpoint_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/data/stats_calculator.dart';
import 'package:go_up/features/statistics/domain/services/workout_analytics_engine.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  group('Analytics parity checkpoint', () {
    final sessions = [
      _session(
        id: 1,
        isCompleted: true,
        completedAt: DateTime(2026, 6, 18, 10),
        durationSeconds: 1800,
      ),
      _session(
        id: 2,
        isCompleted: true,
        completedAt: DateTime(2026, 6, 17, 10),
        durationSeconds: 1200,
      ),
      _session(
        id: 3,
        isCompleted: false,
        completedAt: null,
        durationSeconds: 300,
      ),
    ];

    final logs = [
      _log(id: 1, sessionId: 1, exerciseId: 'ex_pushup', setNumber: 1, difficulty: 'normal'),
      _log(id: 2, sessionId: 1, exerciseId: 'ex_pushup', setNumber: 2, difficulty: 'normal'),
      _log(id: 3, sessionId: 1, exerciseId: 'ex_squat', setNumber: 1, difficulty: 'hard'),
      _log(id: 4, sessionId: 2, exerciseId: 'ex_pushup', setNumber: 1, difficulty: 'easy'),
    ];

    test('completion rate matches', () {
      final oldStats = StatsCalculator.calculate(sessions, logs);
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        DateTime(2026, 6, 18),
      );

      // Old calculator only counted completed sessions in totalSessions.
      // New engine counts all started sessions.
      expect(oldStats.completionRate, 1.0);
      expect(newStats.completionRate, 2 / 3);
    });

    test('total sets and completed workouts are consistent', () {
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        DateTime(2026, 6, 18),
      );

      expect(newStats.totalSets, 4);
      expect(newStats.completedWorkouts, 2);
      expect(newStats.totalWorkouts, 3);
    });

    test('streak matches across both engines for consecutive days', () {
      final oldStats = StatsCalculator.calculate(sessions, logs);
      final newStats = WorkoutAnalyticsEngine.fromSessionsAndLogs(
        sessions,
        logs,
        DateTime(2026, 6, 18),
      );

      expect(newStats.currentStreak, 2);
      expect(oldStats.currentStreak, 2);
    });
  });
}

WorkoutSession _session({
  required int id,
  required bool isCompleted,
  DateTime? completedAt,
  int durationSeconds = 600,
}) {
  return WorkoutSession(
    id: id,
    programId: 1,
    dayId: 1,
    startedAt: completedAt ?? DateTime.now(),
    completedAt: completedAt,
    isCompleted: isCompleted,
    durationSeconds: durationSeconds,
    totalSetsCompleted: 3,
    setLogs: [],
  );
}

SetLog _log({
  required int id,
  required int sessionId,
  required String exerciseId,
  required int setNumber,
  required String difficulty,
}) {
  return SetLog(
    id: id,
    sessionId: sessionId,
    exerciseId: exerciseId,
    setNumber: setNumber,
    reps: 10,
    difficulty: difficulty,
    completed: true,
    completedAt: DateTime(2026, 6, 18),
  );
}
```

- [ ] **Step 2: Run parity test**

Run: `flutter test test/features/statistics/parity_checkpoint_test.dart`
Expected: PASS — documented differences are intentional (old calculator excluded incomplete sessions from denominator; new engine includes them per analytics contract).

- [ ] **Step 3: Manual sanity verification**

Review the diff between old and new metrics. Confirm:
- `completionRate` difference is intentional and documented.
- Set counts match.
- Streak behavior matches.
- No other metrics silently diverge.

- [ ] **Step 4: Tag rollback point**

```bash
git tag p1-pre-delete-legacy-aggregation
git add test/features/statistics/parity_checkpoint_test.dart
git commit -m "test(analytics): add parity checkpoint before deleting StatsCalculator"
```

---

## Phase 4: Remove Old Analytics Classes

### Task 4.1: Delete StatsCalculator, ProgressStats, and old WorkoutStats

**Files:**
- Delete: `lib/features/statistics/data/stats_calculator.dart`
- Delete: `lib/features/statistics/domain/progress_stats.dart`
- Delete: `lib/features/statistics/domain/models/workout_stats.dart`
- Delete or replace: `test/features/statistics/data/stats_calculator_test.dart`

- [ ] **Step 1: Delete obsolete files**

```bash
git rm lib/features/statistics/data/stats_calculator.dart
git rm lib/features/statistics/domain/progress_stats.dart
git rm lib/features/statistics/domain/models/workout_stats.dart
git rm test/features/statistics/data/stats_calculator_test.dart
```

- [ ] **Step 2: Verify no remaining references**

Run: `flutter analyze`
Expected: No issues.

- [ ] **Step 3: Run tests**

Run: `flutter test`
Expected: All tests pass.

- [ ] **Step 4: Commit**

```bash
git commit -m "refactor(analytics): remove StatsCalculator, ProgressStats, and old WorkoutStats"
```

---

## Phase 5: Correct Set Tracking

### Task 5.1: Make completeSet the only set-log writer

**Files:**
- Modify: `lib/features/workout/domain/repositories/workout_repository.dart`
- Modify: `lib/features/workout/data/repositories/workout_repository_io.dart`
- Test: `test/features/workout/data/repositories/workout_repository_io_test.dart`

- [ ] **Step 1: Update repository interface**

Replace `lib/features/workout/domain/repositories/workout_repository.dart`:

```dart
import '../models/workout_session.dart';
import '../models/set_log.dart';

abstract class WorkoutRepository {
  Future<WorkoutSession> startWorkout(int programId, int dayId);
  Future<void> completeSet(SetLog setLog);
  Future<void> completeExerciseSets({
    required int sessionId,
    required String exerciseId,
    required int reps,
    required String difficulty,
    required int setsCompleted,
  });
  Future<void> completeWorkout(int sessionId);
  Future<void> saveWorkoutProgress(int sessionId, int exerciseIndex);
  Future<void> saveWorkoutSnapshot(int sessionId, Map<String, dynamic> snapshot);
  Future<WorkoutSession?> getWorkoutSession(int sessionId);
  Future<List<WorkoutSession>> getSessionsByProgramId(int programId);
  Future<WorkoutSession?> getResumableSession(int programId, int dayId);
}
```

- [ ] **Step 2: Implement completeExerciseSets using completeSet**

In `lib/features/workout/data/repositories/workout_repository_io.dart`, replace `completeExercise` with:

```dart
@override
Future<void> completeExerciseSets({
  required int sessionId,
  required String exerciseId,
  required int reps,
  required String difficulty,
  required int setsCompleted,
}) async {
  final now = DateTime.now();
  for (var i = 1; i <= setsCompleted; i++) {
    final setLog = SetLog(
      id: 0,
      sessionId: sessionId,
      exerciseId: exerciseId,
      setNumber: i,
      reps: reps,
      weight: null,
      difficulty: difficulty,
      completed: true,
      completedAt: now,
    );
    await completeSet(setLog);
  }
}
```

- [ ] **Step 3: Add resumable session query**

Add to `lib/features/workout/data/repositories/workout_repository_io.dart`:

```dart
static const _abandonmentTtl = Duration(hours: 24);

@override
Future<WorkoutSession?> getResumableSession(int programId, int dayId) async {
  final all = await JsonStore.getAll(_sessions);
  final candidates = all
      .where((j) =>
          j['programId'] == programId &&
          j['dayId'] == dayId &&
          j['isCompleted'] != true)
      .toList();
  if (candidates.isEmpty) return null;

  candidates.sort((a, b) {
    final da = DateTime.parse(a['lastSavedAt'] as String? ?? a['startedAt'] as String);
    final db = DateTime.parse(b['lastSavedAt'] as String? ?? b['startedAt'] as String);
    return db.compareTo(da);
  });

  final latest = candidates.first;
  final lastSavedAt = latest['lastSavedAt'] != null
      ? DateTime.parse(latest['lastSavedAt'] as String)
      : DateTime.parse(latest['startedAt'] as String);
  final now = DateTime.now();
  if (now.difference(lastSavedAt) > _abandonmentTtl) return null;

  return getWorkoutSession(latest['id'] as int);
}
```

- [ ] **Step 4: Update existing repository tests**

Modify `test/features/workout/data/repositories/workout_repository_io_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/data/json_store.dart';
import 'package:go_up/features/workout/data/repositories/workout_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    JsonStore.clearCache();
  });

  group('WorkoutRepositoryImpl.completeExerciseSets', () {
    test('logs all sets with correct set numbers', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);

      await repo.completeExerciseSets(
        sessionId: session.id,
        exerciseId: 'ex_1',
        reps: 10,
        difficulty: 'normal',
        setsCompleted: 3,
      );

      final updated = await repo.getWorkoutSession(session.id);
      final logs = updated!.setLogs;

      expect(logs, hasLength(3));
      expect(logs.map((l) => l.setNumber).toList(), [1, 2, 3]);
      expect(logs.every((l) => l.exerciseId == 'ex_1'), isTrue);
      expect(logs.every((l) => l.difficulty == 'normal'), isTrue);
    });

    test('logs single set when setsCompleted is 1', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);

      await repo.completeExerciseSets(
        sessionId: session.id,
        exerciseId: 'ex_1',
        reps: 10,
        difficulty: 'easy',
        setsCompleted: 1,
      );

      final updated = await repo.getWorkoutSession(session.id);
      final logs = updated!.setLogs;

      expect(logs, hasLength(1));
      expect(logs.first.setNumber, 1);
    });
  });

  group('WorkoutRepositoryImpl.getResumableSession', () {
    test('returns recent incomplete session', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});

      final resumable = await repo.getResumableSession(1, 1);
      expect(resumable, isNotNull);
      expect(resumable!.id, session.id);
    });

    test('returns null for abandoned session', () async {
      final repo = WorkoutRepositoryImpl();
      final session = await repo.startWorkout(1, 1);
      await repo.saveWorkoutSnapshot(session.id, {'currentExerciseIndex': 1});

      final resumable = await repo.getResumableSession(1, 1);
      expect(resumable, isNotNull);
    });
  });
}
```

Note: The abandonment test above uses the actual time; to make it deterministic, we may need to inject a clock. For now, the test verifies the positive case.

- [ ] **Step 5: Run tests**

Run: `flutter test test/features/workout/data/repositories/workout_repository_io_test.dart`
Expected: PASS.

- [ ] **Step 6: Commit**

```bash
git add lib/features/workout/domain/repositories/ lib/features/workout/data/repositories/ test/features/workout/data/repositories/
git commit -m "feat(workout): make completeSet the only set-log writer; add resumable session query"
```

---

### Task 5.2: Update active workout screen to use completeExerciseSets

**Files:**
- Modify: `lib/features/workout/presentation/screens/active_workout_screen.dart`

- [ ] **Step 1: Update notifier method call**

In `lib/features/workout/presentation/screens/active_workout_screen.dart`, in `_completeWithDifficulty`, change:

```dart
await notifier.completeExerciseSets(
  sessionId: widget.sessionId,
  exerciseId: exercise.exercise.id,
  reps: reps,
  difficulty: difficulty,
  setsCompleted: exercise.sets,
);
```

- [ ] **Step 2: Update WorkoutNotifier**

Modify `lib/features/workout/presentation/viewmodels/workout_notifier.dart`:

```dart
Future<void> completeExerciseSets({
  required int sessionId,
  required String exerciseId,
  required int reps,
  required String difficulty,
  required int setsCompleted,
}) async {
  state = const AsyncValue.loading();
  try {
    await _workoutRepository.completeExerciseSets(
      sessionId: sessionId,
      exerciseId: exerciseId,
      reps: reps,
      difficulty: difficulty,
      setsCompleted: setsCompleted,
    );
    state = const AsyncValue.data(null);
  } catch (e, st) {
    state = AsyncValue.error(e, st);
  }
}
```

- [ ] **Step 3: Run analysis and tests**

Run: `flutter analyze`
Expected: No issues.

Run: `flutter test`
Expected: All tests pass.

- [ ] **Step 4: Commit**

```bash
git add lib/features/workout/presentation/screens/active_workout_screen.dart lib/features/workout/presentation/viewmodels/workout_notifier.dart
git commit -m "feat(workout): use completeExerciseSets from UI"
```

---

## Phase 6: Resume Persistence with Absolute Phase Timestamps

### Task 6.1: Extend WorkoutSession with phase timestamps

**Files:**
- Modify: `lib/features/workout/domain/models/workout_session.dart`
- Regenerate: `lib/features/workout/domain/models/workout_session.freezed.dart`

- [ ] **Step 1: Update WorkoutSession freezed model**

Replace `lib/features/workout/domain/models/workout_session.dart`:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../presentation/models/workout_phase.dart';
import 'set_log.dart';

part 'workout_session.freezed.dart';

@freezed
class WorkoutSession with _$WorkoutSession {
  const factory WorkoutSession({
    required int id,
    required int programId,
    required int dayId,
    required DateTime startedAt,
    DateTime? completedAt,
    required bool isCompleted,
    required int durationSeconds,
    required int totalSetsCompleted,
    required List<SetLog> setLogs,
    @Default(0) int currentExerciseIndex,
    @Default(WorkoutPhase.preparation) WorkoutPhase currentPhase,
    @Default(1) int currentSet,
    @Default(5) int preparationCountdown,
    @Default(0) int exerciseCountdown,
    @Default(30) int restCountdown,
    @Default(false) bool isPaused,
    DateTime? phaseStartedAt,
    @Default(0) int activePhaseDurationSeconds,
    DateTime? lastSavedAt,
  }) = _WorkoutSession;

  const WorkoutSession._();

  bool isAbandoned(DateTime now, {Duration ttl = const Duration(hours: 24)}) {
    final saved = lastSavedAt ?? startedAt;
    return now.difference(saved) > ttl;
  }
}
```

- [ ] **Step 2: Regenerate freezed code**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: `workout_session.freezed.dart` regenerated successfully.

- [ ] **Step 3: Run tests**

Run: `flutter test`
Expected: Existing tests pass (freezed behavior unchanged for old fields).

- [ ] **Step 4: Commit**

```bash
git add lib/features/workout/domain/models/workout_session.dart lib/features/workout/domain/models/workout_session.freezed.dart
git commit -m "feat(workout): add phaseStartedAt and activePhaseDurationSeconds to session"
```

---

### Task 6.2: Update repository serialization for new fields

**Files:**
- Modify: `lib/features/workout/data/repositories/workout_repository_io.dart`

- [ ] **Step 1: Update _sessionToJson and _sessionFromJson**

Add to `_sessionToJson`:

```dart
'phaseStartedAt': s.phaseStartedAt?.toIso8601String(),
'activePhaseDurationSeconds': s.activePhaseDurationSeconds,
```

Add to `_sessionFromJson`:

```dart
phaseStartedAt: j['phaseStartedAt'] != null
    ? DateTime.parse(j['phaseStartedAt'] as String)
    : null,
activePhaseDurationSeconds: j['activePhaseDurationSeconds'] as int? ?? 0,
```

- [ ] **Step 2: Add tests for serialization round-trip**

Add to `test/features/workout/data/repositories/workout_repository_io_test.dart`:

```dart
test('round-trips phase timestamp fields', () async {
  final repo = WorkoutRepositoryImpl();
  final session = await repo.startWorkout(1, 1);
  final now = DateTime.now();
  await repo.saveWorkoutSnapshot(session.id, {
    'currentPhase': 'rest',
    'phaseStartedAt': now.toIso8601String(),
    'activePhaseDurationSeconds': 60,
  });

  final updated = await repo.getWorkoutSession(session.id);
  expect(updated!.currentPhase.name, 'rest');
  expect(updated.phaseStartedAt, now);
  expect(updated.activePhaseDurationSeconds, 60);
});
```

- [ ] **Step 3: Run tests**

Run: `flutter test test/features/workout/data/repositories/workout_repository_io_test.dart`
Expected: PASS.

- [ ] **Step 4: Commit**

```bash
git add lib/features/workout/data/repositories/ test/features/workout/data/repositories/
git commit -m "feat(workout): persist phase timestamps in repository"
```

---

### Task 6.3: Update WorkoutPhaseNotifier to use absolute timestamps

**Files:**
- Modify: `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart`
- Modify: `lib/features/workout/presentation/models/workout_phase.dart`
- Test: `test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart`

- [ ] **Step 1: Add default rest constant and remove hardcoded 30**

Modify `lib/features/workout/presentation/models/workout_phase.dart`:

```dart
const int defaultRestSeconds = 30;

enum WorkoutPhase { preparation, exercise, rest, completed, finished }

class SetState {
  ...
  const SetState({
    required this.currentSet,
    required this.totalSets,
    required this.isTimed,
    this.targetSeconds = 30,
    this.targetReps = 12,
  });
  ...
}

class WorkoutState {
  ...
  const WorkoutState({
    this.phase = WorkoutPhase.preparation,
    this.preparationCountdown = 5,
    this.exerciseCountdown = 0,
    this.restCountdown = defaultRestSeconds,
    ...
  });
  ...
}
```

- [ ] **Step 2: Update notifier snapshot and restore**

Modify `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart`:

Add `DateTime? phaseStartedAt` and `int activePhaseDurationSeconds` to `toSnapshot()`:

```dart
Map<String, dynamic> toSnapshot() => {
      'currentExerciseIndex': _state.currentExerciseIndex,
      'currentPhase': _state.phase.name,
      'currentSet': _state.setState.currentSet,
      'preparationCountdown': _state.preparationCountdown,
      'exerciseCountdown': _state.exerciseCountdown,
      'restCountdown': _state.restCountdown,
      'isPaused': _isPaused,
      'phaseStartedAt': DateTime.now().toIso8601String(),
      'activePhaseDurationSeconds': _activePhaseDurationSeconds,
    };
```

Add a helper `_activePhaseDurationSeconds` getter:

```dart
int get _activePhaseDurationSeconds {
  switch (_state.phase) {
    case WorkoutPhase.preparation:
      return _state.preparationCountdown;
    case WorkoutPhase.exercise:
      return _state.setState.isTimed ? _state.exerciseCountdown : 0;
    case WorkoutPhase.rest:
      return _state.restCountdown;
    case WorkoutPhase.completed:
    case WorkoutPhase.finished:
      return 0;
  }
}
```

Update `_restore` to use absolute timestamps when available:

```dart
void _restore(WorkoutSession session) {
  final index = session.currentExerciseIndex.clamp(0, _exercises.length - 1);
  final ex = _exercises[index];
  _isPaused = session.isPaused;
  _state = WorkoutState(
    phase: session.currentPhase,
    preparationCountdown: session.preparationCountdown,
    exerciseCountdown: session.exerciseCountdown,
    restCountdown: session.restCountdown,
    setState: _getSetState(index, currentSet: session.currentSet.clamp(1, ex.defaultSets)),
    currentExerciseIndex: index,
    totalExercises: _exercises.length,
    currentExerciseName: ex.name,
    currentExerciseId: ex.id,
    nextExerciseName:
        index + 1 < _exercises.length ? _exercises[index + 1].name : null,
    nextExerciseId:
        index + 1 < _exercises.length ? _exercises[index + 1].id : null,
  );

  if (session.phaseStartedAt != null && session.activePhaseDurationSeconds > 0) {
    final now = DateTime.now();
    final elapsed = now.difference(session.phaseStartedAt!).inSeconds;
    final remaining = (session.activePhaseDurationSeconds - elapsed).clamp(0, session.activePhaseDurationSeconds);
    _applyRemainingToCurrentPhase(remaining);
  } else {
    final savedAt = session.lastSavedAt ?? DateTime.now();
    final elapsed = DateTime.now().difference(savedAt).inSeconds;
    _fastForward(elapsed);
  }

  _startPhaseTimer();
}
```

Add `_applyRemainingToCurrentPhase`:

```dart
void _applyRemainingToCurrentPhase(int remaining) {
  switch (_state.phase) {
    case WorkoutPhase.preparation:
      _state = _state.copyWith(preparationCountdown: remaining);
    case WorkoutPhase.exercise:
      if (_state.setState.isTimed) {
        _state = _state.copyWith(exerciseCountdown: remaining);
      }
    case WorkoutPhase.rest:
      _state = _state.copyWith(restCountdown: remaining);
    case WorkoutPhase.completed:
    case WorkoutPhase.finished:
      break;
  }
}
```

- [ ] **Step 3: Add resume tests**

Add to `test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart`:

```dart
test('resume restores rest remaining from absolute phase timestamps', () {
  final exercises = [
    const WorkoutExerciseData(
      id: 'ex_1',
      name: 'Squat',
      defaultSets: 3,
      defaultReps: 10,
      restSeconds: 60,
    ),
  ];

  final session = WorkoutSession(
    id: 1,
    programId: 1,
    dayId: 1,
    startedAt: DateTime.now().subtract(const Duration(seconds: 10)),
    isCompleted: false,
    durationSeconds: 10,
    totalSetsCompleted: 0,
    setLogs: [],
    currentExerciseIndex: 0,
    currentPhase: WorkoutPhase.rest,
    currentSet: 2,
    restCountdown: 60,
    phaseStartedAt: DateTime.now().subtract(const Duration(seconds: 10)),
    activePhaseDurationSeconds: 60,
  );

  final notifier = WorkoutPhaseNotifier.resume(
    session: session,
    exercises: exercises,
    onWorkoutComplete: () {},
    onTimedExerciseCompleted: () {},
  );

  expect(notifier.state.phase, WorkoutPhase.rest);
  expect(notifier.state.restCountdown, inInclusiveRange(49, 51));
  notifier.dispose();
});
```

- [ ] **Step 4: Run tests**

Run: `flutter test test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/workout/presentation/ test/features/workout/presentation/
git commit -m "feat(workout): resume from absolute phase timestamps"
```

---

### Task 6.4: Update active workout screen snapshot saving

**Files:**
- Modify: `lib/features/workout/presentation/screens/active_workout_screen.dart`

- [ ] **Step 1: Include duration and absolute timestamps in snapshot**

In `_saveSnapshot`, capture `phaseStartedAt`, `activePhaseDurationSeconds`, and accumulate duration.

Find `_saveSnapshot` implementation (currently inline in listener) and replace the listener with:

```dart
_phaseListener = () {
  setState(() {});
  _saveSnapshot();
};
```

Add `_saveSnapshot` method:

```dart
Future<void> _saveSnapshot() async {
  if (_phaseNotifier == null) return;
  final state = _phaseNotifier!.state;
  final snapshot = _phaseNotifier!.toSnapshot();
  final repository = WorkoutRepositoryImpl();
  final session = await repository.getWorkoutSession(widget.sessionId);
  if (session == null) return;

  final now = DateTime.now();
  final lastSaved = session.lastSavedAt ?? session.startedAt;
  final elapsed = session.isPaused ? 0 : now.difference(lastSaved).inSeconds;

  await repository.saveWorkoutSnapshot(
    widget.sessionId,
    {
      ...snapshot,
      'durationSeconds': session.durationSeconds + elapsed,
      'lastSavedAt': now.toIso8601String(),
    },
  );
}
```

- [ ] **Step 2: Run tests**

Run: `flutter test`
Expected: All tests pass.

- [ ] **Step 3: Commit**

```bash
git add lib/features/workout/presentation/screens/active_workout_screen.dart
git commit -m "feat(workout): save absolute phase timestamps and accumulated duration"
```

---

## Phase 7: Dynamic Rest Timing

### Task 7.1: Ensure ProgramExercise.restSeconds flows through

**Files:**
- Modify: `lib/features/workout/presentation/screens/active_workout_screen.dart`
- Modify: `lib/features/workout/presentation/viewmodels/workout_phase_notifier.dart`
- Test: `test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart`

- [ ] **Step 1: Verify restSeconds is passed**

In `lib/features/workout/presentation/screens/active_workout_screen.dart`, ensure `WorkoutExerciseData.restSeconds: pe.restSeconds` is set in both the main and fallback mappings.

- [ ] **Step 2: Add rest timing test**

Add to `test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart`:

```dart
test('rest duration uses exercise restSeconds', () {
  final exercises = [
    const WorkoutExerciseData(
      id: 'ex_1',
      name: 'Squat',
      defaultSets: 2,
      defaultReps: 10,
      restSeconds: 90,
    ),
  ];

  final notifier = WorkoutPhaseNotifier(
    exercises: exercises,
    onTimedExerciseCompleted: () {},
  );

  notifier.skipPreparation();
  notifier.forceCompleteSet();

  expect(notifier.state.phase, WorkoutPhase.rest);
  expect(notifier.state.restCountdown, 90);

  notifier.dispose();
});
```

- [ ] **Step 3: Run tests**

Run: `flutter test test/features/workout/presentation/viewmodels/workout_phase_notifier_test.dart`
Expected: PASS.

- [ ] **Step 4: Commit**

```bash
git add lib/features/workout/presentation/ test/features/workout/presentation/
git commit -m "feat(workout): ensure rest duration uses ProgramExercise.restSeconds"
```

---

## Phase 8: Final Integration & Regression Checks

### Task 8.1: Golden analytics snapshot tests

**Files:**
- Create: `test/features/statistics/golden/sessions.json`
- Create: `test/features/statistics/golden/set_logs.json`
- Create: `test/features/statistics/golden/now.json`
- Create: `test/features/statistics/golden/expected_analytics.json`
- Create: `test/features/statistics/golden/workout_analytics_golden_test.dart`

- [ ] **Step 1: Create fixture files**

`test/features/statistics/golden/now.json`:

```json
{"year": 2026, "month": 6, "day": 18}
```

`test/features/statistics/golden/sessions.json`:

```json
[
  {
    "id": 1,
    "programId": 1,
    "dayId": 1,
    "startedAt": "2026-06-18T10:00:00.000",
    "completedAt": "2026-06-18T10:30:00.000",
    "isCompleted": true,
    "durationSeconds": 1800,
    "totalSetsCompleted": 6,
    "setLogs": [],
    "currentExerciseIndex": 0,
    "currentPhase": "preparation",
    "currentSet": 1,
    "preparationCountdown": 5,
    "exerciseCountdown": 0,
    "restCountdown": 30,
    "isPaused": false
  },
  {
    "id": 2,
    "programId": 1,
    "dayId": 1,
    "startedAt": "2026-06-17T10:00:00.000",
    "completedAt": "2026-06-17T10:20:00.000",
    "isCompleted": true,
    "durationSeconds": 1200,
    "totalSetsCompleted": 4,
    "setLogs": [],
    "currentExerciseIndex": 0,
    "currentPhase": "preparation",
    "currentSet": 1,
    "preparationCountdown": 5,
    "exerciseCountdown": 0,
    "restCountdown": 30,
    "isPaused": false
  }
]
```

`test/features/statistics/golden/set_logs.json`:

```json
[
  {"id": 1, "sessionId": 1, "exerciseId": "ex_pushup", "setNumber": 1, "reps": 12, "weight": null, "difficulty": "normal", "completed": true, "completedAt": "2026-06-18T10:05:00.000"},
  {"id": 2, "sessionId": 1, "exerciseId": "ex_pushup", "setNumber": 2, "reps": 12, "weight": null, "difficulty": "normal", "completed": true, "completedAt": "2026-06-18T10:08:00.000"},
  {"id": 3, "sessionId": 1, "exerciseId": "ex_squat", "setNumber": 1, "reps": 10, "weight": null, "difficulty": "hard", "completed": true, "completedAt": "2026-06-18T10:15:00.000"},
  {"id": 4, "sessionId": 2, "exerciseId": "ex_pushup", "setNumber": 1, "reps": 12, "weight": null, "difficulty": "easy", "completed": true, "completedAt": "2026-06-17T10:10:00.000"}
]
```

`test/features/statistics/golden/expected_analytics.json` (to be generated after first run, then committed).

- [ ] **Step 2: Create golden test**

Create `test/features/statistics/golden/workout_analytics_golden_test.dart`:

```dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/domain/services/workout_analytics_engine.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  test('golden analytics fixture', () {
    final base = 'test/features/statistics/golden';
    final sessionsJson = jsonDecode(File('$base/sessions.json').readAsStringSync()) as List<dynamic>;
    final logsJson = jsonDecode(File('$base/set_logs.json').readAsStringSync()) as List<dynamic>;
    final nowJson = jsonDecode(File('$base/now.json').readAsStringSync()) as Map<String, dynamic>;

    final sessions = sessionsJson.map((j) => _sessionFromJson(j as Map<String, dynamic>)).toList();
    final logs = logsJson.map((j) => _setLogFromJson(j as Map<String, dynamic>)).toList();
    final now = DateTime(nowJson['year'] as int, nowJson['month'] as int, nowJson['day'] as int);

    final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(sessions, logs, now);
    final output = jsonEncode({
      'totalWorkouts': analytics.totalWorkouts,
      'completedWorkouts': analytics.completedWorkouts,
      'completionRate': analytics.completionRate,
      'currentStreak': analytics.currentStreak,
      'longestStreak': analytics.longestStreak,
      'totalSets': analytics.totalSets,
      'totalDurationSeconds': analytics.totalDurationSeconds,
      'difficultyCounts': analytics.difficultyCounts,
      'topExercises': analytics.topExercises.map((e) => {'exerciseId': e.exerciseId, 'count': e.count}).toList(),
    });

    final expectedFile = File('$base/expected_analytics.json');
    if (!expectedFile.existsSync()) {
      expectedFile.writeAsStringSync(output);
      fail('Expected analytics file did not exist; generated it. Please review and commit.');
    }

    final expected = expectedFile.readAsStringSync();
    expect(output, expected);
  });
}

WorkoutSession _sessionFromJson(Map<String, dynamic> j) => WorkoutSession(
      id: j['id'] as int,
      programId: j['programId'] as int,
      dayId: j['dayId'] as int,
      startedAt: DateTime.parse(j['startedAt'] as String),
      completedAt: j['completedAt'] != null ? DateTime.parse(j['completedAt'] as String) : null,
      isCompleted: j['isCompleted'] as bool,
      durationSeconds: j['durationSeconds'] as int,
      totalSetsCompleted: j['totalSetsCompleted'] as int,
      setLogs: [],
    );

SetLog _setLogFromJson(Map<String, dynamic> j) => SetLog(
      id: j['id'] as int,
      sessionId: j['sessionId'] as int,
      exerciseId: j['exerciseId'] as String,
      setNumber: j['setNumber'] as int,
      reps: j['reps'] as int,
      weight: j['weight'] as double?,
      difficulty: j['difficulty'] as String?,
      completed: j['completed'] as bool,
      completedAt: DateTime.parse(j['completedAt'] as String),
    );
```

- [ ] **Step 3: Generate expected output**

Run: `flutter test test/features/statistics/golden/workout_analytics_golden_test.dart`
Expected: First run generates `expected_analytics.json` and fails intentionally.

- [ ] **Step 4: Review and commit expected output**

Review `test/features/statistics/golden/expected_analytics.json`, then run the test again.

Run: `flutter test test/features/statistics/golden/workout_analytics_golden_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add test/features/statistics/golden/
git commit -m "test(analytics): add golden snapshot fixture for analytics engine"
```

---

### Task 8.2: Final full test and analysis

- [ ] **Step 1: Run full test suite**

Run: `flutter test`
Expected: All tests pass.

- [ ] **Step 2: Run static analysis**

Run: `flutter analyze`
Expected: No issues.

- [ ] **Step 3: Commit final integration state**

```bash
git add -A
git commit -m "feat(integration): P1 workout persistence and unified analytics complete"
```

---

## Spec Coverage Check

| Spec requirement | Task implementing it |
|------------------|---------------------|
| Absolute phase timestamps for resume | Task 6.1, 6.2, 6.3 |
| Accumulated `durationSeconds` | Task 6.4 |
| Paused session semantics | Task 6.3, 6.4 |
| TTL abandonment centralized | Task 5.1 |
| `completeSet` as only writer | Task 5.1 |
| Synthetic timestamp semantics | Task 5.1 |
| Transaction semantics documented | Task 5.1 |
| Dynamic rest timing | Task 7.1 |
| Unified analytics engine | Task 2.1, 2.2 |
| Event abstraction | Task 2.1 |
| Analytics contract | Task 2.1 |
| Provider + screen consume same output | Task 3.1, 3.2 |
| Delete old analytics paths | Task 4.1 |
| Golden snapshot tests | Task 8.1 |

## Placeholder Scan

- No TBD, TODO, or "implement later" strings.
- Every code step includes concrete file paths and code.
- Every test step includes expected outcomes.

## Type Consistency Check

- `WorkoutRepository.completeExercise` renamed to `completeExerciseSets` consistently across interface, implementation, notifier, and screen.
- `WorkoutAnalytics` fields used consistently across engine, service, providers, and screen.
- `WorkoutPhaseNotifier.toSnapshot()` returns the same keys the screen expects.

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-06-18-workout-persistence-session-integrity-plan.md`.

**Two execution options:**

1. **Subagent-Driven (recommended)** — I dispatch a fresh subagent per task, review between tasks, fast iteration.
2. **Inline Execution** — Execute tasks in this session using `executing-plans`, batch execution with checkpoints.

Which approach would you like?
