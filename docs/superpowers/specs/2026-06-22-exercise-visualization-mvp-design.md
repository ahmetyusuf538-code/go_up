# Exercise Visualization MVP — Design Spec

> **Status:** Approved  
> **Date:** 2026-06-22  
> **Goal:** Scalable hybrid exercise visualization infrastructure.  
> **MVP scope:** Procedural skeleton live in active workout, WEBP pipeline ready but empty, graceful fallback everywhere.

---

## Architecture Overview

```
ExerciseVisualization (Coordinator Widget)
│
├── ExerciseVisualizationCache
│   ├── memoize renderer results per exerciseId
│   └── image precache for WEBP assets (future)
│
├── ExerciseVisualizationLayout (enum)
│   ├── dualPanel (front + side, row)
│   └── single (tek gorunum)
│
├── AnimatedCrossfade (coordinator level)
│   └── renderer degisince / asset yuklenince smooth gecis
│
├── ExerciseRendererResolver
│   ├── hasAsset(exerciseId) → Future<bool>
│   └── resolve(exerciseId) → ExerciseVisualizationConfig
│           ├── RendererType.webp  → assetPath
│           └── RendererType.skeleton → SkeletonAnimationData
│
├── [future] WebpRenderer implements ExerciseRenderer
│   └── local WEBP asset → widget
│
└── SkeletonRenderer implements ExerciseRenderer
    └── wraps existing SkeletonPreview + SkeletonPainter (ADAPTER)
        ├── padding, scaling, theme, antialias
        └── NO modification to procedural motor
```

---

## Key Design Decisions

### 1. Strategy Pattern with Abstract Renderer

```dart
abstract interface class ExerciseRenderer {
  Widget build(BuildContext context, {double height, ColorScheme? overrideColors});
}
```

- `SkeletonRenderer`: wraps `SkeletonPreview` + `SkeletonPainter` as adapter. **Does NOT modify** the procedural motor — regression risk zero.
- `WebpRenderer` (future): renders local WEBP assets. Infrastructure ready, `hasAsset()` returns `false` today.

### 2. Async Resolver → Config Object

```dart
class ExerciseVisualizationConfig {
  final RendererType type;
  final String? assetPath;
  final SkeletonAnimationData? skeletonData;
  final Duration? transitionDuration;
  final ColorScheme? overrideColors;
  final bool supportsDualPanel;
}
```

- `hasAsset()` is `Future<bool>` — not sync, because Flutter asset bundles behave differently in web/release.
- Config object lets coordinator manage preload/cache/analytics, keeps renderers stateless.

### 3. Coordinator-Level Crossfade

- `AnimatedCrossfade` lives in `ExerciseVisualization`, not inside any renderer.
- Handles: renderer switch, asset late-load, fallback transitions.

### 4. Adapter Isolation

- `SkeletonRenderer` delegates to existing `SkeletonPreview` + `SkeletonPainter`.
- Wrapper adds: padding, responsive scaling, theme colors, antialiasing, background.
- **Zero changes** to `skeleton_painter.dart`, `skeleton_preview.dart`, or any template.

### 5. Graceful Fallback

Any error (corrupt asset, unknown exercise, unsupported movement, preload fail) → `SkeletonRenderer`.
User never sees a broken widget.

### 6. WEBP Pipeline (Infrastructure Ready, Zero Assets)

```
assets/exercises/webp/{exerciseId}/
├── {exerciseId}_front.webp
└── {exerciseId}_side.webp
```

- `hasAsset()` → `false` for all exercises today.
- `WebpRenderer` class exists but is never selected by resolver.
- When assets arrive: drop files into folder, `hasAsset()` returns `true`, system auto-switches.

### 7. Cache Layer

```dart
class ExerciseVisualizationCache {
  final _renderers = <String, ExerciseRenderer>{};
  ExerciseRenderer get(String exerciseId);
  void put(String exerciseId, ExerciseRenderer renderer);
}
```

- Memoizes renderer per `exerciseId` — no rebuild on crossfade.
- Image precache extension point for WEBP.

### 8. Layout Enum

```dart
enum ExerciseVisualizationLayout { dualPanel, single }
```

- `dualPanel`: front/side side-by-side (Row with divider).
- `single`: single view. Future: landscape, tablet, fullscreen.

---

## 5 Pilot Exercises

| Exercise | ID | Has Keyframes | Skeleton Template |
|----------|----|---------------|-------------------|
| Squat | `ex_legs_001` | Yes | `SquatTemplate` |
| Push Up | `ex_chest_001` | Yes | `PushTemplate` |
| Plank | `ex_core_001` | Yes | `PlankTemplate` |
| Shoulder Press | `ex_shoulder_002` | Yes | `PushTemplate` |
| Lat Pulldown | `ex_back_002` | Yes | `MobilityTemplate` |

All 5 are in `KeyframeDatabase` with dedicated keyframes. All templates exist in `exercise_mapper.dart`.

**Remaining 84 exercises**: template-based procedural rendering via `SkeletonPainter` fallback (no keyframes, angle interpolation).

---

## Active Workout Integration

Replace the static `ExerciseVisualWidget` (metadata card, height 220) with `ExerciseVisualization(exerciseId, layout: dualPanel)`.

**Before:**
```
Column:
  ExerciseVisualWidget (static card, 220px)
  ...
```

**After:**
```
Column:
  ExerciseVisualization (animated, dual panel, 220px)
  ...
```

The existing `_buildExistingExerciseContent` method wires the new widget in. All other screen elements (sets/reps, instructions, difficulty buttons) remain unchanged.

---

## Files

### New Files
| File | Purpose |
|------|---------|
| `lib/features/workout/presentation/widgets/exercise_visualization.dart` | Coordinator widget |
| `lib/features/workout/presentation/renderers/exercise_renderer.dart` | Abstract interface |
| `lib/features/workout/presentation/renderers/exercise_renderer_resolver.dart` | Async resolver + config |
| `lib/features/workout/presentation/renderers/skeleton_renderer.dart` | Skeletal adapter |
| `lib/features/workout/presentation/renderers/webp_renderer.dart` | WEBP renderer (future) |
| `lib/features/workout/presentation/cache/exercise_visualization_cache.dart` | Renderer cache |
| `lib/features/workout/presentation/models/exercise_visualization_config.dart` | Config model |
| `lib/features/workout/presentation/models/exercise_visualization_layout.dart` | Layout enum |

### Modified Files
| File | Change |
|------|--------|
| `lib/features/workout/presentation/screens/active_workout_screen.dart` | Wire visualization into exercise phase |

### Tests
| File | Purpose |
|------|---------|
| `test/features/workout/presentation/widgets/exercise_visualization_test.dart` | Coordinator widget tests |
| `test/features/workout/presentation/renderers/exercise_renderer_resolver_test.dart` | Resolver tests |
| `test/features/workout/presentation/renderers/skeleton_renderer_test.dart` | Renderer adapter tests |
| `test/features/workout/presentation/cache/exercise_visualization_cache_test.dart` | Cache tests |

---

## Non-Goals (MVP)
- No WEBP asset production
- No UI redesign beyond replacing the static metadata card
- No modification to `SkeletonPainter`, templates, or keyframe database
- No movement engine changes
- No remote GIF/Lottie integration

---

## Success Criteria
- [x] All 89 exercises render (5 with keyframes, 84 with template-based procedural fallback)
- [x] `hasAsset()` returns `false` for all — no broken references
- [x] Any error → procedural fallback, no broken widget
- [x] Existing 251 tests still pass
- [x] `flutter analyze` clean on all new files
- [x] Active workout screen shows animated skeleton instead of static card
- [x] Crossfade works when switching exercises
- [x] WebP pipeline infrastructure ready for future asset drop-in
