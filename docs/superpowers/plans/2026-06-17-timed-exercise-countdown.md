# Timed Exercise Countdown Timer — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add interactive circular progress countdown timer for time-based exercises (plank, wall sit) in the active workout screen.

**Architecture:** New `ExerciseTimer` widget with `Timer.periodic` + `WidgetsBindingObserver` for lifecycle management. Exercise model gets `exerciseType` + `durationSeconds`. Workout screen checks `exerciseType` to render timer vs standard card. No additional persistence.

**Tech Stack:** Flutter, `dart:async` (Timer), `WidgetsBindingObserver`, freezed models

---

### Task 1: Add ExerciseType enum

**Files:**
- Modify: `lib/core/domain/enums.dart`

- [ ] **Step 1: Add enum**

```dart
enum ExerciseType { reps, timed }
```

Add at end of file (before the closing, no newline issues).

- [ ] **Step 2: Commit**

```bash
git add lib/core/domain/enums.dart
git commit -m "feat: add ExerciseType enum (reps, timed)"
```

---

### Task 2: Update Exercise model

**Files:**
- Modify: `lib/features/exercise_library/domain/models/exercise.dart`

- [ ] **Step 1: Add fields to freezed Exercise factory**

Add two optional parameters to the `const factory Exercise({...})`:

```dart
@Default(ExerciseType.reps) ExerciseType exerciseType,
int? durationSeconds,
```

Place them after `caloriePerMinute`. Add `DurationType` import.

- [ ] **Step 2: Regenerate freezed files**

```bash
dart run build_runner build --delete-conflicting-outputs
```

- [ ] **Step 3: Verify compilation**

```bash
flutter analyze lib/features/exercise_library/
```
Expected: no errors.

- [ ] **Step 4: Commit**

```bash
git add lib/features/exercise_library/domain/models/exercise.dart lib/features/exercise_library/domain/models/exercise.freezed.dart
git commit -m "feat: add exerciseType and durationSeconds to Exercise model"
```

---

### Task 3: Tag timed exercises in exercises.json

**Files:**
- Modify: `assets/exercises.json`

- [ ] **Step 1: Add exerciseType and durationSeconds to timed exercises**

For each timed exercise, add two fields:
```json
"exerciseType": "timed",
"durationSeconds": <value>
```

Exercises to tag:
- `ex_core_001` (Plank): durationSeconds = 30
- `ex_core_002` (Side Plank): durationSeconds = 30
- `ex_legs_004` (Wall Sit): durationSeconds = 30

- [ ] **Step 2: Verify JSON is valid**

```bash
flutter analyze
```
Expected: no errors (JSON deserialization happens at runtime, not compile-time).

- [ ] **Step 3: Commit**

```bash
git add assets/exercises.json
git commit -m "feat: tag plank, side plank, wall sit as timed exercises (30s)"
```

---

### Task 4: Build ExerciseTimer widget

**Files:**
- Create: `lib/features/workout/presentation/widgets/exercise_timer.dart`

- [ ] **Step 1: Implement the widget**

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExerciseTimer extends StatefulWidget {
  final int durationSeconds;
  final VoidCallback onCompleted;

  const ExerciseTimer({
    super.key,
    required this.durationSeconds,
    required this.onCompleted,
  });

  @override
  State<ExerciseTimer> createState() => _ExerciseTimerState();
}

class _ExerciseTimerState extends State<ExerciseTimer>
    with WidgetsBindingObserver {
  late int _remainingSeconds;
  bool _isPaused = false;
  bool _isCompleted = false;
  Timer? _timer;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationSeconds;
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _pauseTimer(background: true);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isPaused || _isCompleted) return;
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        }
        if (_remainingSeconds <= 0) {
          _isCompleted = true;
          _timer?.cancel();
          HapticFeedback.heavyImpact();
          widget.onCompleted();
        }
      });
    });
  }

  void _pauseTimer({bool background = false}) {
    if (_isPaused || _isCompleted) return;
    setState(() {
      _isPaused = true;
      _pausedAt = DateTime.now();
    });
    _timer?.cancel();
  }

  void _resumeTimer() {
    if (!_isPaused || _isCompleted) return;
    setState(() => _isPaused = false);
    _startTimer();
  }

  void _togglePause() {
    if (_isCompleted) return;
    if (_isPaused) {
      _resumeTimer();
    } else {
      _pauseTimer();
    }
  }

  double get _progress =>
      _remainingSeconds / widget.durationSeconds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _isCompleted
        ? const Color(0xFF1D9E75)
        : _isPaused
            ? theme.colorScheme.primary.withAlpha(150)
            : theme.colorScheme.primary;

    return GestureDetector(
      onTap: _togglePause,
      child: SizedBox(
        width: 120,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: CircularProgressIndicator(
                value: _isCompleted ? 1.0 : _progress,
                strokeWidth: 8,
                backgroundColor: color.withAlpha(40),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            if (_isCompleted)
              const Icon(Icons.check, size: 40, color: Color(0xFF1D9E75))
            else if (_isPaused)
              const Icon(Icons.play_arrow_rounded, size: 40, color: Colors.white70)
            else
              Text(
                '${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/workout/presentation/widgets/exercise_timer.dart
git commit -m "feat: add ExerciseTimer widget with pause/resume and lifecycle management"
```

---

### Task 5: Integrate timer into active workout screen

**Files:**
- Modify: `lib/features/workout/presentation/screens/active_workout_screen.dart`

- [ ] **Step 1: Add import**

```dart
import '../widgets/exercise_timer.dart';
```

- [ ] **Step 2: Modify exercise card rendering**

In the `build` method, find the section where the exercise number circle and info chips are rendered (around the `Container(width: 72, height: 72...` block).

Replace the exercise number circle (the `Container(width: 72, height: 72, decoration: BoxDecoration(...)`) with:

For timed exercises:
```dart
if (exercise.exercise.exerciseType == ExerciseType.timed) ...[
  ExerciseTimer(
    durationSeconds: exercise.exercise.durationSeconds ?? 30,
    onCompleted: () => setState(() {}),
  ),
] else ...[
  // Existing exercise number circle code
  Container(
    width: 72, height: 72, ...
  ),
]
```

- [ ] **Step 3: Modify difficulty buttons visibility**

Wrap the difficulty buttons section with a conditional — show only when timer is completed for timed exercises, or always for rep-based:

For the `_DifficultyButton` row, wrap in a condition:
```dart
// For timed: show only after timer completed; for reps: always show
if (exercise.exercise.exerciseType == ExerciseType.reps || _showTimedDifficulty)
```

Add a state variable `_showTimedDifficulty = false`. The `onCompleted` callback should set this to `true`:
```dart
onCompleted: () => setState(() {
  _showTimedDifficulty = true;
}),
```

Wait — this approach is fragile because `onCompleted` from `ExerciseTimer` fires once, but the parent needs to track which exercise index it was for. A better approach: track completion state in the parent.

Actually, simplest approach: add a `_timedExerciseCompleted` bool. When timed exercise's `onCompleted` fires:
```dart
onCompleted: () => setState(() => _timedExerciseCompleted = true),
```

Then difficulty buttons visibility:
```dart
if (exercise.exercise.exerciseType == ExerciseType.reps || _timedExerciseCompleted)
```

Reset `_timedExerciseCompleted = false` after advancing to next exercise.

- [ ] **Step 4: Modify _completeWithDifficulty for timed exercises**

For timed exercises, the `reps` parameter needs to be the duration seconds:
```dart
final reps = exercise.exercise.exerciseType == ExerciseType.timed
    ? (exercise.exercise.durationSeconds ?? 0)
    : int.tryParse(exercise.reps) ?? 0;
```

Also, `_completeWithDifficulty` has `String difficulty` parameter — for timed exercises this comes from the difficulty button tap as usual.

After completing, reset `_timedExerciseCompleted = false`.

- [ ] **Step 5: Add ExerciseType import**

```dart
import '../../../../core/domain/enums.dart';
```
(Check if already imported — `enums.dart` is likely already imported.)

- [ ] **Step 6: Run flutter analyze**

```bash
flutter analyze lib/features/workout/presentation/screens/active_workout_screen.dart
```
Expected: no errors.

- [ ] **Step 7: Commit**

```bash
git add lib/features/workout/presentation/screens/active_workout_screen.dart
git commit -m "feat: integrate ExerciseTimer into active workout screen for timed exercises"
```

---

### Task 6: Write tests

**Files:**
- Create: `test/features/workout/exercise_timer_test.dart`

- [ ] **Step 1: Write widget test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/widgets/exercise_timer.dart';

void main() {
  testWidgets('timer displays initial duration', (tester) async {
    var completed = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExerciseTimer(
          durationSeconds: 30,
          onCompleted: () => completed = true,
        ),
      ),
    ));

    expect(find.text('00:30'), findsOneWidget);
    expect(completed, false);
  });

  testWidgets('timer counts down', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExerciseTimer(
          durationSeconds: 30,
          onCompleted: () {},
        ),
      ),
    ));

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:28'), findsOneWidget);
  });

  testWidgets('pressing pauses timer', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExerciseTimer(
          durationSeconds: 30,
          onCompleted: () {},
        ),
      ),
    ));

    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();

    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('pressing again resumes timer', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExerciseTimer(
          durationSeconds: 30,
          onCompleted: () {},
        ),
      ),
    ));

    // Pause
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // Resume
    await tester.tap(find.byType(ExerciseTimer));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    expect(find.text('00:30'), findsOneWidget); // still at 30 since time didn't advance during pause
  });

  testWidgets('timer completes and fires callback', (tester) async {
    var completed = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExerciseTimer(
          durationSeconds: 1,
          onCompleted: () => completed = true,
        ),
      ),
    ));

    await tester.pump(const Duration(seconds: 2));
    expect(completed, true);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests**

```bash
flutter test test/features/workout/exercise_timer_test.dart
```
Expected: all 5 pass.

- [ ] **Step 3: Commit**

```bash
git add test/features/workout/exercise_timer_test.dart
git commit -m "test: add ExerciseTimer widget tests"
```

---

### Task 7: Final validation

- [ ] **Step 1: Run flutter analyze**

```bash
flutter analyze lib/features/workout/ lib/core/domain/enums.dart lib/features/exercise_library/
```
Expected: no errors.

- [ ] **Step 2: Run all tests**

```bash
flutter test
```
Expected: existing tests unaffected.

- [ ] **Step 3: Commit if needed**

No code changes — validation step only.
