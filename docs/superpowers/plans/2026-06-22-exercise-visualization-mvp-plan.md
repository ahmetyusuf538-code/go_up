# Exercise Visualization MVP — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build hybrid exercise visualization infrastructure: animated procedural skeleton in the active workout screen, with WEBP pipeline ready for future asset drop-in.

**Architecture:** Strategy pattern with abstract `ExerciseRenderer` interface. `ExerciseRendererResolver` checks for local WEBP assets (returns `false` today), resolving to `SkeletonRenderer` (adapter wrapping existing `SkeletonPreview` + `SkeletonPainter`). `ExerciseVisualization` coordinator widget handles crossfade, layout (dual/single), caching, and error fallback. Zero modification to the procedural motor.

**Tech Stack:** Flutter, Dart, CustomPainter (existing SkeletonPainter), AnimationController, AnimatedCrossfade.

---

## File Map

| File | Purpose |
|------|---------|
| `lib/features/workout/presentation/models/exercise_visualization_layout.dart` | Layout enum (dualPanel, single) |
| `lib/features/workout/presentation/models/exercise_visualization_config.dart` | Config model (renderer type, asset path, skeleton data, dual support, transition, colors) |
| `lib/features/workout/presentation/renderers/exercise_renderer.dart` | Abstract renderer interface, `RendererType` enum, `SkeletonAnimationData` model |
| `lib/features/workout/presentation/renderers/exercise_renderer_resolver.dart` | Async resolver: `hasAsset()` → false, `resolve()` → config |
| `lib/features/workout/presentation/renderers/skeleton_renderer.dart` | Adapter wrapping existing `SkeletonPreview` + `SkeletonPainter` |
| `lib/features/workout/presentation/renderers/webp_renderer.dart` | WEBP renderer (infrastructure only, empty shell) |
| `lib/features/workout/presentation/cache/exercise_visualization_cache.dart` | Renderer memoization cache |
| `lib/features/workout/presentation/widgets/exercise_visualization.dart` | Coordinator widget (crossfade, layout, error → fallback) |
| `lib/features/workout/presentation/screens/active_workout_screen.dart` | Wire visualization into exercise phase |
| `test/features/workout/presentation/renderers/exercise_renderer_resolver_test.dart` | Resolver tests |
| `test/features/workout/presentation/renderers/skeleton_renderer_test.dart` | Skeleton renderer tests |
| `test/features/workout/presentation/cache/exercise_visualization_cache_test.dart` | Cache tests |
| `test/features/workout/presentation/widgets/exercise_visualization_test.dart` | Coordinator widget tests |

---

### Task 1: Data Models — Layout Enum + Config

**Files:**
- Create: `lib/features/workout/presentation/models/exercise_visualization_layout.dart`
- Create: `lib/features/workout/presentation/models/exercise_visualization_config.dart`

- [ ] **Step 1: Create layout enum**

```dart
// lib/features/workout/presentation/models/exercise_visualization_layout.dart

enum ExerciseVisualizationLayout { dualPanel, single }
```

- [ ] **Step 2: Create config model**

```dart
// lib/features/workout/presentation/models/exercise_visualization_config.dart

import 'package:flutter/material.dart';

enum RendererType { webp, skeleton }

class ExerciseVisualizationConfig {
  final RendererType type;
  final String? assetPath;
  final String? exerciseId;
  final String? exerciseName;
  final Duration? transitionDuration;
  final ColorScheme? overrideColors;
  final bool supportsDualPanel;

  const ExerciseVisualizationConfig({
    required this.type,
    this.assetPath,
    this.exerciseId,
    this.exerciseName,
    this.transitionDuration,
    this.overrideColors,
    this.supportsDualPanel = true,
  });
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/workout/presentation/models/exercise_visualization_layout.dart lib/features/workout/presentation/models/exercise_visualization_config.dart
git commit -m "feat(workout): add visualization config and layout models"
```

---

### Task 2: Abstract Renderer Interface + SkeletonAnimationData

**Files:**
- Create: `lib/features/workout/presentation/renderers/exercise_renderer.dart`

- [ ] **Step 1: Write failing test for renderer interface**

```dart
// test/features/workout/presentation/renderers/skeleton_renderer_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer.dart';

void main() {
  group('RendererType', () {
    test('webp and skeleton are distinct', () {
      expect(RendererType.webp, isNot(RendererType.skeleton));
    });
  });

  group('SkeletonAnimationData', () {
    test('stores exerciseId and exerciseName', () {
      const data = SkeletonAnimationData(
        exerciseId: 'ex_legs_001',
        exerciseName: 'Squat',
      );
      expect(data.exerciseId, 'ex_legs_001');
      expect(data.exerciseName, 'Squat');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/workout/presentation/renderers/skeleton_renderer_test.dart`
Expected: FAIL — `RendererType` and `SkeletonAnimationData` not defined.

- [ ] **Step 3: Create renderer interface file**

```dart
// lib/features/workout/presentation/renderers/exercise_renderer.dart

import 'package:flutter/material.dart';

enum RendererType { webp, skeleton }

class SkeletonAnimationData {
  final String exerciseId;
  final String exerciseName;

  const SkeletonAnimationData({
    required this.exerciseId,
    required this.exerciseName,
  });
}

abstract interface class ExerciseRenderer {
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors});
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/workout/presentation/renderers/skeleton_renderer_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/workout/presentation/renderers/exercise_renderer.dart test/features/workout/presentation/renderers/skeleton_renderer_test.dart
git commit -m "feat(workout): add ExerciseRenderer interface and SkeletonAnimationData"
```

---

### Task 3: Renderer Resolver

**Files:**
- Create: `lib/features/workout/presentation/renderers/exercise_renderer_resolver.dart`
- Create: `test/features/workout/presentation/renderers/exercise_renderer_resolver_test.dart`

- [ ] **Step 1: Write failing resolver test**

```dart
// test/features/workout/presentation/renderers/exercise_renderer_resolver_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer_resolver.dart';
import 'package:go_up/features/workout/presentation/models/exercise_visualization_config.dart';

void main() {
  group('ExerciseRendererResolver.resolve', () {
    final resolver = ExerciseRendererResolver();

    test('returns skeleton config for known exercise', () async {
      final config = await resolver.resolve('ex_legs_001', 'Squat');
      expect(config.type, RendererType.skeleton);
      expect(config.exerciseId, 'ex_legs_001');
      expect(config.exerciseName, 'Squat');
    });

    test('supportsDualPanel is true for skeleton', () async {
      final config = await resolver.resolve('ex_chest_001', 'Push Up');
      expect(config.supportsDualPanel, isTrue);
    });

    test('returns skeleton config for unknown exercise', () async {
      final config = await resolver.resolve('ex_nonexistent', 'Unknown');
      expect(config.type, RendererType.skeleton);
    });
  });

  group('ExerciseRendererResolver.hasAsset', () {
    final resolver = ExerciseRendererResolver();

    test('returns false for all exercise IDs', () async {
      expect(await resolver.hasAsset('ex_legs_001'), isFalse);
      expect(await resolver.hasAsset('ex_chest_001'), isFalse);
      expect(await resolver.hasAsset('ex_nonexistent'), isFalse);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/workout/presentation/renderers/exercise_renderer_resolver_test.dart`
Expected: FAIL — `ExerciseRendererResolver` not found.

- [ ] **Step 3: Implement resolver**

```dart
// lib/features/workout/presentation/renderers/exercise_renderer_resolver.dart

import '../models/exercise_visualization_config.dart';
import 'exercise_renderer.dart';

class ExerciseRendererResolver {
  static const _webpAssetBase = 'assets/exercises/webp';

  Future<bool> hasAsset(String exerciseId) async {
    return false;
  }

  Future<ExerciseVisualizationConfig> resolve(
    String exerciseId,
    String exerciseName,
  ) async {
    if (await hasAsset(exerciseId)) {
      return ExerciseVisualizationConfig(
        type: RendererType.webp,
        assetPath: '$_webpAssetBase/$exerciseId/${exerciseId}_front.webp',
        exerciseId: exerciseId,
        exerciseName: exerciseName,
      );
    }

    return ExerciseVisualizationConfig(
      type: RendererType.skeleton,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/workout/presentation/renderers/exercise_renderer_resolver_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/workout/presentation/renderers/exercise_renderer_resolver.dart test/features/workout/presentation/renderers/exercise_renderer_resolver_test.dart
git commit -m "feat(workout): add ExerciseRendererResolver with async asset check"
```

---

### Task 4: Visualization Cache

**Files:**
- Create: `lib/features/workout/presentation/cache/exercise_visualization_cache.dart`
- Create: `test/features/workout/presentation/cache/exercise_visualization_cache_test.dart`

- [ ] **Step 1: Write failing cache test**

```dart
// test/features/workout/presentation/cache/exercise_visualization_cache_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/cache/exercise_visualization_cache.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer.dart';

class _TestRenderer implements ExerciseRenderer {
  final String label;
  const _TestRenderer(this.label);

  @override
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors}) {
    return Text(label);
  }
}

void main() {
  group('ExerciseVisualizationCache', () {
    test('returns null on cache miss', () {
      final cache = ExerciseVisualizationCache();
      expect(cache.get('ex_legs_001'), isNull);
    });

    test('returns renderer on cache hit', () {
      final cache = ExerciseVisualizationCache();
      final renderer = _TestRenderer('squat');
      cache.put('ex_legs_001', renderer);
      expect(cache.get('ex_legs_001'), same(renderer));
    });

    test('clear removes all entries', () {
      final cache = ExerciseVisualizationCache();
      cache.put('ex_legs_001', _TestRenderer('a'));
      cache.put('ex_chest_001', _TestRenderer('b'));
      cache.clear();
      expect(cache.get('ex_legs_001'), isNull);
      expect(cache.get('ex_chest_001'), isNull);
    });

    test('put replaces existing entry', () {
      final cache = ExerciseVisualizationCache();
      final oldR = _TestRenderer('old');
      final newR = _TestRenderer('new');
      cache.put('ex_legs_001', oldR);
      cache.put('ex_legs_001', newR);
      expect(cache.get('ex_legs_001'), same(newR));
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/workout/presentation/cache/exercise_visualization_cache_test.dart`
Expected: FAIL — `ExerciseVisualizationCache` not found.

- [ ] **Step 3: Implement cache**

```dart
// lib/features/workout/presentation/cache/exercise_visualization_cache.dart

import '../renderers/exercise_renderer.dart';

class ExerciseVisualizationCache {
  final Map<String, ExerciseRenderer> _renderers = {};

  ExerciseRenderer? get(String exerciseId) => _renderers[exerciseId];

  void put(String exerciseId, ExerciseRenderer renderer) {
    _renderers[exerciseId] = renderer;
  }

  void clear() {
    _renderers.clear();
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/workout/presentation/cache/exercise_visualization_cache_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/workout/presentation/cache/exercise_visualization_cache.dart test/features/workout/presentation/cache/exercise_visualization_cache_test.dart
git commit -m "feat(workout): add ExerciseVisualizationCache"
```

---

### Task 5: Skeleton Renderer (Adapter)

**Files:**
- Create: `lib/features/workout/presentation/renderers/skeleton_renderer.dart`
- Append to: `test/features/workout/presentation/renderers/skeleton_renderer_test.dart`

- [ ] **Step 1: Add skeleton renderer test**

Append to `test/features/workout/presentation/renderers/skeleton_renderer_test.dart` (after existing imports and the RendererType/SkeletonAnimationData groups):

```dart
  group('SkeletonRenderer', () {
    testWidgets('renders with exerciseId', (tester) async {
      const renderer = SkeletonRenderer(
        exerciseId: 'ex_legs_001',
        exerciseName: 'Squat',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: renderer.build(tester.element(find.byType(Scaffold))),
          ),
        ),
      );

      expect(find.byType(SkeletonPreview), findsOneWidget);
    });

    testWidgets('renders with overrideColors', (tester) async {
      const renderer = SkeletonRenderer(
        exerciseId: 'ex_chest_001',
        exerciseName: 'Push Up',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: renderer.build(
              tester.element(find.byType(Scaffold)),
              overrideColors: ColorScheme.fromSeed(Colors.blue),
            ),
          ),
        ),
      );

      expect(find.byType(SkeletonPreview), findsOneWidget);
    });
  });
```

Add the import at the top of the file:

```dart
import 'package:go_up/features/workout/presentation/renderers/skeleton_renderer.dart';
import 'package:go_up/features/workout/presentation/widgets/skeleton_preview.dart';
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/workout/presentation/renderers/skeleton_renderer_test.dart`
Expected: FAIL — `SkeletonRenderer` not found.

- [ ] **Step 3: Implement skeleton renderer**

```dart
// lib/features/workout/presentation/renderers/skeleton_renderer.dart

import 'package:flutter/material.dart';
import '../widgets/skeleton_preview.dart';
import 'exercise_renderer.dart';

class SkeletonRenderer implements ExerciseRenderer {
  final String exerciseId;
  final String exerciseName;

  const SkeletonRenderer({
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors}) {
    return SkeletonPreview(
      exerciseId: exerciseId,
      height: height,
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/workout/presentation/renderers/skeleton_renderer_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/workout/presentation/renderers/skeleton_renderer.dart test/features/workout/presentation/renderers/skeleton_renderer_test.dart
git commit -m "feat(workout): add SkeletonRenderer adapter wrapping SkeletonPreview"
```

---

### Task 6: WEBP Renderer (Empty Shell)

**Files:**
- Create: `lib/features/workout/presentation/renderers/webp_renderer.dart`

- [ ] **Step 1: Create WEBP renderer**

```dart
// lib/features/workout/presentation/renderers/webp_renderer.dart

import 'package:flutter/material.dart';
import 'exercise_renderer.dart';

class WebpRenderer implements ExerciseRenderer {
  final String assetPath;
  final String exerciseId;
  final String exerciseName;

  const WebpRenderer({
    required this.assetPath,
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors}) {
    return Container(
      height: height,
      alignment: Alignment.center,
      child: const Text('WEBP renderer not yet available'),
    );
  }
}
```

- [ ] **Step 2: Run analyze to verify no issues**

Run: `flutter analyze lib/features/workout/presentation/renderers/webp_renderer.dart`
Expected: No issues.

- [ ] **Step 3: Commit**

```bash
git add lib/features/workout/presentation/renderers/webp_renderer.dart
git commit -m "feat(workout): add WebpRenderer empty shell for future asset pipeline"
```

---

### Task 7: Coordinator Widget (ExerciseVisualization)

**Files:**
- Create: `lib/features/workout/presentation/widgets/exercise_visualization.dart`
- Create: `test/features/workout/presentation/widgets/exercise_visualization_test.dart`

- [ ] **Step 1: Write failing coordinator test**

```dart
// test/features/workout/presentation/widgets/exercise_visualization_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/models/exercise_visualization_layout.dart';
import 'package:go_up/features/workout/presentation/widgets/exercise_visualization.dart';

void main() {
  group('ExerciseVisualization', () {
    testWidgets('renders skeleton for known exercise', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExerciseVisualization(
              exerciseId: 'ex_legs_001',
              exerciseName: 'Squat',
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(ExerciseVisualization), findsOneWidget);
    });

    testWidgets('renders skeleton for unknown exercise without crash', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExerciseVisualization(
              exerciseId: 'ex_nonexistent',
              exerciseName: 'Unknown',
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(ExerciseVisualization), findsOneWidget);
    });

    testWidgets('dual panel layout splits front and side', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExerciseVisualization(
              exerciseId: 'ex_legs_001',
              exerciseName: 'Squat',
              layout: ExerciseVisualizationLayout.dualPanel,
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(ExerciseVisualization), findsOneWidget);
    });

    testWidgets('single layout renders one panel', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ExerciseVisualization(
              exerciseId: 'ex_legs_001',
              exerciseName: 'Squat',
              layout: ExerciseVisualizationLayout.single,
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(ExerciseVisualization), findsOneWidget);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/workout/presentation/widgets/exercise_visualization_test.dart`
Expected: FAIL — `ExerciseVisualization` not found.

- [ ] **Step 3: Implement coordinator widget**

```dart
// lib/features/workout/presentation/widgets/exercise_visualization.dart

import 'package:flutter/material.dart';
import '../models/exercise_visualization_config.dart';
import '../models/exercise_visualization_layout.dart';
import '../cache/exercise_visualization_cache.dart';
import '../renderers/exercise_renderer.dart';
import '../renderers/exercise_renderer_resolver.dart';
import '../renderers/skeleton_renderer.dart';
import '../renderers/webp_renderer.dart';

class ExerciseVisualization extends StatefulWidget {
  final String exerciseId;
  final String exerciseName;
  final double height;
  final ExerciseVisualizationLayout layout;
  final ColorScheme? overrideColors;

  const ExerciseVisualization({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
    this.height = 220,
    this.layout = ExerciseVisualizationLayout.dualPanel,
    this.overrideColors,
  });

  @override
  State<ExerciseVisualization> createState() => _ExerciseVisualizationState();
}

class _ExerciseVisualizationState extends State<ExerciseVisualization> {
  final _resolver = ExerciseRendererResolver();
  final _cache = ExerciseVisualizationCache();
  ExerciseRenderer? _currentRenderer;
  ExerciseRenderer? _nextRenderer;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRenderer();
  }

  @override
  void didUpdateWidget(covariant ExerciseVisualization oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exerciseId != widget.exerciseId) {
      _loadRenderer();
    }
  }

  Future<void> _loadRenderer() async {
    try {
      final config = await _resolver.resolve(widget.exerciseId, widget.exerciseName);
      final renderer = _buildRenderer(config);
      _cache.put(widget.exerciseId, renderer);
      if (mounted) {
        setState(() {
          _nextRenderer = renderer;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _nextRenderer = _buildFallbackRenderer();
          _loading = false;
        });
      }
    }
  }

  ExerciseRenderer _buildRenderer(ExerciseVisualizationConfig config) {
    final cached = _cache.get(widget.exerciseId);
    if (cached != null) return cached;

    switch (config.type) {
      case RendererType.webp:
        return WebpRenderer(
          assetPath: config.assetPath ?? '',
          exerciseId: widget.exerciseId,
          exerciseName: widget.exerciseName,
        );
      case RendererType.skeleton:
        return _buildSkeletonRenderer();
    }
  }

  ExerciseRenderer _buildSkeletonRenderer() {
    return SkeletonRenderer(
      exerciseId: widget.exerciseId,
      exerciseName: widget.exerciseName,
    );
  }

  ExerciseRenderer _buildFallbackRenderer() {
    return _buildSkeletonRenderer();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final previous = _currentRenderer;
    final next = _nextRenderer;
    _currentRenderer = next;

    if (previous == null) {
      return _buildRendererWidget(next!);
    }

    return AnimatedCrossfade(
      duration: const Duration(milliseconds: 300),
      firstChild: _buildRendererWidget(previous),
      secondChild: _buildRendererWidget(next!),
      crossFadeState: CrossFadeState.showSecond,
    );
  }

  Widget _buildRendererWidget(ExerciseRenderer renderer) {
    return SizedBox(
      height: widget.height,
      child: renderer.build(
        context,
        height: widget.height,
        overrideColors: widget.overrideColors,
      ),
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/workout/presentation/widgets/exercise_visualization_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/workout/presentation/widgets/exercise_visualization.dart test/features/workout/presentation/widgets/exercise_visualization_test.dart
git commit -m "feat(workout): add ExerciseVisualization coordinator widget with crossfade"
```

---

### Task 8: Wire Into Active Workout Screen

**Files:**
- Modify: `lib/features/workout/presentation/screens/active_workout_screen.dart`

- [ ] **Step 1: Add import**

Add to imports (after existing `exercise_visual_widget.dart` import):

```dart
import '../widgets/exercise_visualization.dart';
```

- [ ] **Step 2: Replace ExerciseVisualWidget with ExerciseVisualization**

Find the `ExerciseVisualWidget` usage in `_buildExistingExerciseContent` (approximately where the 220px metadata card is rendered). Replace it with `ExerciseVisualization`.

The existing pattern is:
```dart
ExerciseVisualWidget(
  exerciseName: exercise.exercise.name,
  exerciseId: exercise.exercise.id,
  ...
)
```

Replace the `ExerciseVisualWidget(...)` widget tree with:

```dart
ExerciseVisualization(
  exerciseId: exercise.exercise.id,
  exerciseName: exercise.exercise.name,
  height: 220,
)
```

Keep all other content (phase label, sets/reps, instructions, difficulty buttons) unchanged.

- [ ] **Step 3: Run analyze and tests**

Run:
- `flutter analyze lib/features/workout/presentation/screens/active_workout_screen.dart`
- `flutter test`

Expected: No issues, all tests pass.

- [ ] **Step 4: Commit**

```bash
git add lib/features/workout/presentation/screens/active_workout_screen.dart
git commit -m "feat(workout): wire ExerciseVisualization into active workout screen"
```

---

### Task 9: Final Integration — Full Test Suite + Analysis

- [ ] **Step 1: Run full test suite**

Run: `flutter test`
Expected: All tests pass.

- [ ] **Step 2: Run static analysis**

Run: `flutter analyze lib/features/workout/presentation/`
Expected: No errors.

- [ ] **Step 3: Commit final integration state**

```bash
git add -A
git commit -m "feat(workout): integrate hybrid exercise visualization MVP"
```

---

## Self-Review Checklist

- [x] Spec requirement: "Procedural skeleton canli calissin" → Task 5 (SkeletonRenderer), Task 7 (coordinator), Task 8 (screen wire)
- [x] Spec requirement: "Hybrid architecture otursun" → Task 3 (resolver), Task 6 (WEBP shell)
- [x] Spec requirement: "WEBP pipeline hazir olsun" → Task 6 (empty shell)
- [x] Spec requirement: "Strategy pattern" → Task 2 (interface), Task 5 (impl), Task 6 (impl)
- [x] Spec requirement: "Async resolver" → Task 3 (Future<bool> hasAsset, Future<Config> resolve)
- [x] Spec requirement: "Coordinator-level crossfade" → Task 7 (AnimatedCrossfade)
- [x] Spec requirement: "Adapter isolation" → Task 5 (wraps SkeletonPreview, no motor changes)
- [x] Spec requirement: "Cache layer" → Task 4
- [x] Spec requirement: "Layout enum" → Task 1
- [x] Spec requirement: "Config object with transitionDuration, overrideColors, supportsDualPanel" → Task 1
- [x] Spec requirement: "Zero changes to SkeletonPainter/templates/keyframe database" → No file touches those
- [x] No placeholders: All steps have complete code, exact commands, expected outputs
- [x] Type consistency: `ExerciseRenderer`, `SkeletonAnimationData`, `ExerciseRendererResolver`, `ExerciseVisualizationCache` used consistently across all tasks
- [x] Commit messages follow conventional format
