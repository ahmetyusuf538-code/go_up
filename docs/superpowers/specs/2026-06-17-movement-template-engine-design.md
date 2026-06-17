# MovementTemplate Engine (Core Animation System)

**Status:** Design approved, implementing
**Date:** 2026-06-17
**Depends on:** None (greenfield, UI-independent)

---

## 1. Overview

Procedural, deterministic, parametric movement animation engine. Represents 89 exercises as reusable movement templates producing `Pose2D` output. Zero Flutter dependencies — pure Dart with `dart:math`.

### Core Constraints

- Deterministic: same `(t, MovementParams)` → same `Pose2D` always
- Stateless: no internal mutation, no `Random()`
- UI-independent: no Flutter imports
- Time-based: normalized `t ∈ [0.0, 1.0]` with easing

---

## 2. File Structure

```
lib/features/movement_engine/
├── domain/
│   ├── models/
│   │   ├── pose2d.dart
│   │   ├── movement_phase.dart
│   │   └── movement_params.dart
│   ├── easing.dart
│   └── movement_template.dart
├── templates/
│   ├── squat_template.dart
│   ├── lunge_template.dart
│   ├── push_template.dart
│   ├── plank_template.dart
│   ├── jump_template.dart
│   └── mobility_template.dart
test/
└── features/movement_engine/
    ├── determinism_test.dart
    ├── smoothness_test.dart
    └── template/
        ├── squat_template_test.dart
        ├── lunge_template_test.dart
        └── ...
```

---

## 3. Data Models

### 3.1 Pose2D — Dual-Segment Skeleton

```dart
class Pose2D {
  // Head relative to shoulder center
  final double headX, headY;
  // Torso
  final double shoulderWidth;   // normalized 0-1
  final double hipHeight;       // normalized 0-1
  final double spineCurve;      // -1 (backbend) .. 1 (forward bend)

  // Upper body: shoulder + elbow (radians)
  final double leftShoulderAngle, leftElbowAngle;
  final double rightShoulderAngle, rightElbowAngle;

  // Lower body: hip + knee (radians)
  final double leftHipAngle, leftKneeAngle;
  final double rightHipAngle, rightKneeAngle;
}
```

Single-segment fallback: templates that don't need dual segments set elbow/knee = 0 (fully extended).

### 3.2 MovementPhase

```dart
enum MovementPhase { start, eccentric, hold, concentric, end }
```

Phase detection uses **original linear t** (not eased t):
```
t < 0.125 → start
t < 0.375 → eccentric
t < 0.625 → hold
t < 0.875 → concentric
else     → end
```

### 3.3 MovementParams

```dart
class MovementParams {
  final double intensity;   // 0.0 - 1.0
  final double width;       // stance / spread
  final double depth;       // movement amplitude
  final double asymmetry;   // 0 = symmetric, 1 = fully asymmetric
  final double tempo;       // speed multiplier

  const MovementParams({
    this.intensity = 0.5, this.width = 0.5, this.depth = 0.5,
    this.asymmetry = 0, this.tempo = 1.0,
  });
}
```

---

## 4. Easing Functions (pure math, no Flutter)

```dart
// domain/easing.dart
import 'dart:math';

double cubicEaseInOut(double t) =>
    t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2;

double cubicEaseOut(double t) => 1 - pow(1 - t, 3);

double sinusoidal(double t) => sin(t * pi);

double linear(double t) => t;
```

---

## 5. MovementTemplate Contract

```dart
abstract class MovementTemplate {
  /// Eased pose (t is passed through ease() before computation)
  Pose2D frontPose(double t, MovementParams params);
  Pose2D sidePose(double t, MovementParams params);

  /// Phase detection on linear t (not eased)
  MovementPhase phase(double t);

  /// Joint angle constraints { "leftKneeAngle": maxRadians, ... }
  Map<String, double> constraints();

  /// Override per template. Default: cubic ease-in-out.
  double ease(double t) => cubicEaseInOut(t);
}
```

Flow: `frontPose(ease(t), params)` — caller or template applies easing inside `frontPose`/`sidePose`. Phase uses raw `t`.

---

## 6. Template Specifications

### 6.1 SquatTemplate — cubic ease-in-out (default)
- Symmetric bilateral movement
- Hip + knee dominance
- `depth` controls descent depth
- `width` controls stance width
- `leftLegAngle == rightLegAngle` (symmetry)

### 6.2 LungeTemplate — cubic ease-in-out (default)
- Asymmetric split stance
- Front leg: hip + knee flex; back leg: hip extend + knee slight flex
- `asymmetry` controls weight distribution
- `width` controls stride length

### 6.3 PushTemplate — cubic ease-in-out (default)
- Horizontal body line (push-up position)
- Shoulder + elbow flexion
- Spine stability constraint (spineCurve near 0)
- `depth` controls chest descent

### 6.4 PlankTemplate — sinusoidal easing override
- Static hold pose
- Micro oscillation via `sin(t * 2 * pi)` multiplied by small amplitude (~0.02)
- Spine alignment constraint (spineCurve = 0)
- `intensity` controls oscillation amplitude

### 6.5 JumpTemplate — cubic ease-out override
- Vertical displacement via `hipHeight` modulation
- Airborne phase at t=0.5 (hipHeight contracts)
- Landing: knee flex absorption
- `intensity` controls jump height

### 6.6 MobilityTemplate — linear easing override
- Oscillatory limb motion (arm circles, hip circles)
- Low amplitude spine rotation
- `asymmetry` can create unilateral movement
- `width` controls rotation radius

---

## 7. Easing Distribution

| Template | Easing | Reason |
|----------|--------|--------|
| Squat, Push, Lunge | Cubic ease-in-out (default) | Inertia, direction change at bottom |
| Jump | Cubic ease-out | Acceleration on takeoff, damped landing |
| Plank | Sinusoidal | Micro-oscillation, static tremor |
| Mobility | Linear | Constant-speed circular/oscillatory motion |

---

## 8. Determinism Guarantees

- Pure functions only — no `Random()`, no external state
- All math via `dart:math` (platform-independent)
- Same `(t, MovementParams)` → identical `Pose2D` across all runs/platforms
- Templates stateless — no cached/interpolated state between calls

---

## 9. Test Strategy

| Test | What it verifies |
|------|-----------------|
| Determinism snapshot | Same `(t, params)` → identical `Pose2D` output every call |
| Smoothness | Pose values change continuously as t increases (no jumps) |
| Phase mapping | `phase(t)` returns correct phase for each t range |
| Constraints | `constraints()` values are respected by template output |
| Front/side consistency | Front and side are projections of the same movement state |
| Easing correctness | Default cubic on Squat, sinusoidal on Plank, etc. |
| Boundary | t=0 and t=1 produce valid, non-NaN poses |
