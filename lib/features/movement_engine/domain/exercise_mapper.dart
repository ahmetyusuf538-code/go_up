import '../templates/squat_template.dart';
import '../templates/lunge_template.dart';
import '../templates/push_template.dart';
import '../templates/plank_template.dart';
import '../templates/jump_template.dart';
import '../templates/mobility_template.dart';
import '../domain/movement_template.dart';
import '../domain/models/movement_params.dart';

class ExerciseMapping {
  final MovementTemplate template;
  final MovementParams params;

  const ExerciseMapping({required this.template, required this.params});
}

final _defaultMapping = ExerciseMapping(
  template: SquatTemplate(),
  params: const MovementParams(),
);

final Map<String, ExerciseMapping> exerciseMappings = {
  // ============================================================
  // SQUAT GROUP — bilateral lower body (both legs together)
  // ============================================================
  'ex_legs_001': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 1.0),
  ),
  'ex_legs_003': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 0.7, intensity: 0.6),
  ),
  'ex_legs_006': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 0.85, width: 0.8),
  ),
  'ex_legs_010': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 1.0, tempo: 1.5),
  ),
  'ex_back_007': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 0.8, intensity: 0.75),
  ),
  'ex_back_008': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 0.65, tempo: 0.8),
  ),
  'ex_pelvic_010': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 0.7, intensity: 0.6, tempo: 0.8),
  ),
  'ex_fullbody_005': ExerciseMapping(
    template: SquatTemplate(),
    params: const MovementParams(depth: 0.85, tempo: 1.1, intensity: 0.7),
  ),

  // ============================================================
  // LUNGE GROUP — asymmetric lower body
  // ============================================================
  'ex_legs_002': ExerciseMapping(
    template: LungeTemplate(),
    params: const MovementParams(asymmetry: 0.8, depth: 0.85),
  ),
  'ex_legs_007': ExerciseMapping(
    template: LungeTemplate(),
    params: const MovementParams(asymmetry: 0.7, depth: 0.7),
  ),
  'ex_legs_008': ExerciseMapping(
    template: LungeTemplate(),
    params: const MovementParams(asymmetry: 0.75, depth: 0.6, tempo: 0.8),
  ),
  'ex_legs_009': ExerciseMapping(
    template: LungeTemplate(),
    params: const MovementParams(asymmetry: 0.85, depth: 0.9),
  ),
  'ex_cardio_006': ExerciseMapping(
    template: LungeTemplate(),
    params: const MovementParams(asymmetry: 0.8, tempo: 1.4, depth: 0.6),
  ),
  'ex_cardio_009': ExerciseMapping(
    template: LungeTemplate(),
    params: const MovementParams(asymmetry: 0.7, tempo: 1.2, depth: 0.6),
  ),
  'ex_cardio_010': ExerciseMapping(
    template: LungeTemplate(),
    params: const MovementParams(asymmetry: 0.6, tempo: 1.3, depth: 0.5),
  ),

  // ============================================================
  // PUSH GROUP — horizontal/vertical pushing movements
  // ============================================================
  'ex_legs_005': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.6, intensity: 0.5),
  ),
  'ex_chest_001': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.7, intensity: 0.65),
  ),
  'ex_chest_002': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.45),
  ),
  'ex_chest_003': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.55, intensity: 0.5),
  ),
  'ex_chest_004': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.75, width: 0.3, intensity: 0.75),
  ),
  'ex_chest_005': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.65, width: 0.85, intensity: 0.6),
  ),
  'ex_chest_006': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.6, intensity: 0.7),
  ),
  'ex_chest_007': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.55, width: 0.8),
  ),
  'ex_chest_008': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.7, intensity: 0.75),
  ),
  'ex_chest_009': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.7, asymmetry: 0.6, intensity: 0.85),
  ),
  'ex_chest_010': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.65, intensity: 0.6),
  ),
  'ex_shoulder_001': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.75, intensity: 0.75),
  ),
  'ex_shoulder_002': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.7, intensity: 0.75),
  ),
  'ex_shoulder_003': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.5, width: 0.8, intensity: 0.5),
  ),
  'ex_shoulder_004': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.5),
  ),
  'ex_shoulder_005': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.65, intensity: 0.65),
  ),
  'ex_shoulder_006': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.5, width: 0.7, intensity: 0.5),
  ),
  'ex_shoulder_007': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.7, tempo: 0.9, intensity: 0.75),
  ),
  'ex_shoulder_008': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.3, intensity: 0.5),
  ),
  'ex_shoulder_010': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.55, intensity: 0.65),
  ),
  'ex_arms_003': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.7, intensity: 0.7),
  ),
  'ex_arms_004': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.45),
  ),
  'ex_arms_005': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.65, intensity: 0.6),
  ),
  'ex_arms_007': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.55, intensity: 0.55),
  ),
  'ex_arms_010': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.7, width: 0.3, intensity: 0.7),
  ),
  'ex_fullbody_003': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.85, tempo: 1.3, intensity: 0.9),
  ),
  'ex_fullbody_008': ExerciseMapping(
    template: PushTemplate(),
    params: const MovementParams(depth: 0.8, tempo: 1.2, intensity: 0.85),
  ),

  // ============================================================
  // PLANK GROUP — static holds / isometric exercises
  // ============================================================
  'ex_legs_004': ExerciseMapping(
    template: PlankTemplate(),
    params: const MovementParams(depth: 0.75, intensity: 0.65),
  ),
  'ex_core_001': ExerciseMapping(
    template: PlankTemplate(),
    params: const MovementParams(intensity: 0.7, depth: 0.0),
  ),
  'ex_core_002': ExerciseMapping(
    template: PlankTemplate(),
    params: const MovementParams(intensity: 0.75, asymmetry: 0.5, depth: 0.0),
  ),
  'ex_core_010': ExerciseMapping(
    template: PlankTemplate(),
    params: const MovementParams(intensity: 0.8, depth: 0.0),
  ),
  'ex_pelvic_005': ExerciseMapping(
    template: PlankTemplate(),
    params: const MovementParams(depth: 1.0, intensity: 0.75),
  ),
  'ex_pelvic_006': ExerciseMapping(
    template: PlankTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.35, tempo: 0.5),
  ),
  'ex_fullbody_009': ExerciseMapping(
    template: PlankTemplate(),
    params: const MovementParams(intensity: 0.7, depth: 0.0, tempo: 0.8),
  ),

  // ============================================================
  // JUMP GROUP — explosive / jumping / cardio drills
  // ============================================================
  'ex_cardio_001': ExerciseMapping(
    template: JumpTemplate(),
    params: const MovementParams(tempo: 1.5, depth: 0.6, intensity: 0.65),
  ),
  'ex_cardio_002': ExerciseMapping(
    template: JumpTemplate(),
    params: const MovementParams(tempo: 1.6, depth: 0.5, intensity: 0.7),
  ),
  'ex_cardio_003': ExerciseMapping(
    template: JumpTemplate(),
    params: const MovementParams(tempo: 1.4, depth: 0.4, intensity: 0.6),
  ),
  'ex_cardio_004': ExerciseMapping(
    template: JumpTemplate(),
    params: const MovementParams(tempo: 1.3, depth: 0.8, intensity: 0.85),
  ),
  'ex_cardio_008': ExerciseMapping(
    template: JumpTemplate(),
    params: const MovementParams(tempo: 1.6, depth: 0.7, intensity: 0.8),
  ),
  'ex_cardio_007': ExerciseMapping(
    template: JumpTemplate(),
    params: const MovementParams(tempo: 1.1, depth: 0.4, intensity: 0.5),
  ),

  // ============================================================
  // MOBILITY GROUP — stretches, mobility drills, accessory
  // ============================================================
  'ex_back_001': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.5, tempo: 0.7),
  ),
  'ex_back_002': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, depth: 0.4, tempo: 0.7),
  ),
  'ex_back_003': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.4, intensity: 0.5, tempo: 0.7),
  ),
  'ex_back_004': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.45, tempo: 0.7),
  ),
  'ex_back_005': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, asymmetry: 0.5, intensity: 0.65),
  ),
  'ex_back_006': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, intensity: 0.55),
  ),
  'ex_back_009': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, width: 0.7, intensity: 0.5),
  ),
  'ex_back_010': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, width: 0.7, intensity: 0.5),
  ),
  'ex_shoulder_009': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.55, intensity: 0.55),
  ),
  'ex_arms_001': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, intensity: 0.5),
  ),
  'ex_arms_002': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, intensity: 0.55),
  ),
  'ex_arms_006': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.55, intensity: 0.5),
  ),
  'ex_arms_008': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.3, intensity: 0.35),
  ),
  'ex_arms_009': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, asymmetry: 0.6, intensity: 0.55),
  ),
  'ex_core_003': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, depth: 0.4, tempo: 0.8),
  ),
  'ex_core_004': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, depth: 0.35, tempo: 0.9),
  ),
  'ex_core_005': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.6, depth: 0.45, tempo: 0.9),
  ),
  'ex_core_006': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, tempo: 1.2, depth: 0.5),
  ),
  'ex_core_007': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.6, depth: 0.4, intensity: 0.6),
  ),
  'ex_core_008': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.6, tempo: 0.8),
  ),
  'ex_core_009': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.4, depth: 0.3, tempo: 1.1),
  ),
  'ex_pelvic_001': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(intensity: 0.4, depth: 0.0, tempo: 0.5),
  ),
  'ex_pelvic_002': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(intensity: 0.45, depth: 0.0, tempo: 1.4),
  ),
  'ex_pelvic_003': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.4, intensity: 0.4, tempo: 0.6),
  ),
  'ex_pelvic_004': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, width: 0.8, intensity: 0.35, tempo: 0.5),
  ),
  'ex_pelvic_007': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.4, tempo: 0.6),
  ),
  'ex_pelvic_008': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, width: 0.85, intensity: 0.35, tempo: 0.5),
  ),
  'ex_pelvic_009': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.0, intensity: 0.3, tempo: 0.4),
  ),
  'ex_mobility_001': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, intensity: 0.4, tempo: 0.6),
  ),
  'ex_mobility_002': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.6, depth: 0.6, tempo: 0.6),
  ),
  'ex_mobility_003': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.5, asymmetry: 0.5, tempo: 0.7),
  ),
  'ex_mobility_004': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.4, tempo: 0.7),
  ),
  'ex_mobility_005': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.3, asymmetry: 0.5, tempo: 0.7),
  ),
  'ex_mobility_006': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.6, depth: 0.5, tempo: 0.6),
  ),
  'ex_mobility_007': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.7, depth: 0.6, intensity: 0.45, tempo: 0.5),
  ),
  'ex_mobility_008': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, intensity: 0.45, tempo: 0.5),
  ),
  'ex_mobility_009': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, width: 0.7, tempo: 0.6),
  ),
  'ex_mobility_010': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.3, tempo: 0.7),
  ),
  'ex_cardio_005': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, tempo: 1.3, depth: 0.6, intensity: 0.6),
  ),
  'ex_fullbody_001': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, depth: 0.4, tempo: 0.8, intensity: 0.65),
  ),
  'ex_fullbody_002': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.6, depth: 0.7, intensity: 0.8, tempo: 0.7),
  ),
  'ex_fullbody_004': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(depth: 0.6, tempo: 1.2, intensity: 0.7),
  ),
  'ex_fullbody_006': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, depth: 0.6, intensity: 0.75),
  ),
  'ex_fullbody_007': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, depth: 0.8, tempo: 1.1, intensity: 0.85),
  ),
  'ex_fullbody_010': ExerciseMapping(
    template: MobilityTemplate(),
    params: const MovementParams(asymmetry: 0.5, depth: 0.3, intensity: 0.65),
  ),
};

ExerciseMapping getExerciseMapping(String exerciseId) =>
    exerciseMappings[exerciseId] ?? _defaultMapping;
