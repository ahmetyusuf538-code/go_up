import 'package:flutter/painting.dart';
import 'pose_frame.dart';

class ExercisePoseDatabase {
  static final Map<String, List<PoseFrame>> poses = _buildPoses();

  static Map<String, List<PoseFrame>> _buildPoses() {
    const standHead = Offset(0.50, 0.25);
    const standLeftHand = Offset(0.30, 0.50);
    const standRightHand = Offset(0.70, 0.50);
    const standLeftFoot = Offset(0.35, 0.88);
    const standRightFoot = Offset(0.65, 0.88);
    const standTorso = 1.57;

    return {
      // ====================================================================
      // SQUAT GROUP (12)
      // ====================================================================
      'ex_legs_001': [
        PoseFrame(head: standHead, leftHand: standLeftHand, rightHand: standRightHand, leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.58), leftHand: Offset(0.25, 0.45), rightHand: Offset(0.75, 0.45), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.65),
      ],
      'ex_legs_002': [
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.52), rightHand: Offset(0.70, 0.48), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.28), leftHand: Offset(0.22, 0.68), rightHand: Offset(0.75, 0.50), leftFoot: Offset(0.28, 0.88), rightFoot: Offset(0.58, 0.82), torsoAngle: 1.42),
      ],
      'ex_legs_003': [
        PoseFrame(head: Offset(0.42, 0.35), leftHand: Offset(0.28, 0.55), rightHand: Offset(0.68, 0.55), leftFoot: Offset(0.28, 0.68), rightFoot: Offset(0.55, 0.68), torsoAngle: 1.20),
        PoseFrame(head: Offset(0.42, 0.38), leftHand: Offset(0.30, 0.60), rightHand: Offset(0.66, 0.60), leftFoot: Offset(0.22, 0.58), rightFoot: Offset(0.60, 0.58), torsoAngle: 1.30),
      ],
      'ex_legs_004': [
        PoseFrame(head: standHead, leftHand: standLeftHand, rightHand: standRightHand, leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.38, 0.70), rightHand: Offset(0.62, 0.70), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.35),
      ],
      'ex_legs_005': [
        PoseFrame(head: standHead, leftHand: standLeftHand, rightHand: standRightHand, leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.18), leftHand: Offset(0.28, 0.48), rightHand: Offset(0.72, 0.48), leftFoot: Offset(0.35, 0.78), rightFoot: Offset(0.65, 0.78), torsoAngle: 1.60),
      ],
      'ex_legs_006': [
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.32, 0.82), rightHand: Offset(0.68, 0.82), leftFoot: Offset(0.40, 0.92), rightFoot: Offset(0.60, 0.92), torsoAngle: 0.00),
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.32, 0.82), rightHand: Offset(0.68, 0.82), leftFoot: Offset(0.40, 0.92), rightFoot: Offset(0.60, 0.92), torsoAngle: -0.50),
      ],
      'ex_legs_007': [
        PoseFrame(head: standHead, leftHand: standLeftHand, rightHand: standRightHand, leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.28), leftHand: Offset(0.25, 0.55), rightHand: Offset(0.72, 0.52), leftFoot: Offset(0.38, 0.55), rightFoot: Offset(0.68, 0.88), torsoAngle: 1.50),
      ],
      'ex_legs_008': [
        PoseFrame(head: standHead, leftHand: standLeftHand, rightHand: standRightHand, leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.45), leftHand: Offset(0.22, 0.60), rightHand: Offset(0.78, 0.60), leftFoot: Offset(0.22, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 1.35),
      ],
      'ex_legs_009': [
        PoseFrame(head: standHead, leftHand: Offset(0.30, 0.48), rightHand: Offset(0.72, 0.48), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.32), leftHand: Offset(0.25, 0.62), rightHand: Offset(0.75, 0.55), leftFoot: Offset(0.32, 0.88), rightFoot: Offset(0.62, 0.60), torsoAngle: 1.38),
      ],
      'ex_legs_010': [
        PoseFrame(head: standHead, leftHand: Offset(0.22, 0.52), rightHand: Offset(0.78, 0.52), leftFoot: Offset(0.28, 0.88), rightFoot: Offset(0.72, 0.88), torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.20, 0.48), rightHand: Offset(0.80, 0.48), leftFoot: Offset(0.20, 0.88), rightFoot: Offset(0.80, 0.88), torsoAngle: 0.78),
      ],
      'ex_legs_011': [
        PoseFrame(head: Offset(0.50, 0.58), leftHand: Offset(0.28, 0.48), rightHand: Offset(0.72, 0.48), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.65),
        PoseFrame(head: Offset(0.50, 0.10), leftHand: Offset(0.18, 0.20), rightHand: Offset(0.82, 0.20), leftFoot: Offset(0.38, 0.60), rightFoot: Offset(0.62, 0.60), torsoAngle: 1.65),
      ],
      'ex_legs_012': [
        PoseFrame(head: standHead, leftHand: standLeftHand, rightHand: standRightHand, leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.28, 0.52), rightHand: Offset(0.72, 0.52), leftFoot: Offset(0.38, 0.85), rightFoot: Offset(0.62, 0.85), torsoAngle: 1.52),
      ],

      // ====================================================================
      // PUSH GROUP — Chest (5)
      // ====================================================================
      'ex_chest_001': [
        PoseFrame(head: Offset(0.50, 0.35), leftHand: Offset(0.25, 0.45), rightHand: Offset(0.75, 0.45), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.28, 0.52), rightHand: Offset(0.72, 0.52), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 0.22),
      ],
      'ex_chest_002': [
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.20, 0.42), rightHand: Offset(0.80, 0.42), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.00),
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.00),
      ],
      'ex_chest_003': [
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.28, 0.48), rightHand: Offset(0.72, 0.48), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.00),
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.10, 0.50), rightHand: Offset(0.90, 0.50), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.00),
      ],
      'ex_chest_004': [
        PoseFrame(head: Offset(0.50, 0.60), leftHand: Offset(0.22, 0.38), rightHand: Offset(0.78, 0.38), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.25),
        PoseFrame(head: Offset(0.50, 0.60), leftHand: Offset(0.32, 0.52), rightHand: Offset(0.68, 0.52), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.25),
      ],
      'ex_chest_005': [
        PoseFrame(head: Offset(0.50, 0.72), leftHand: Offset(0.28, 0.38), rightHand: Offset(0.72, 0.38), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: -0.20),
        PoseFrame(head: Offset(0.50, 0.72), leftHand: Offset(0.18, 0.52), rightHand: Offset(0.82, 0.52), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: -0.20),
      ],

      // ====================================================================
      // PUSH GROUP — Shoulders (5)
      // ====================================================================
      'ex_shoulder_001': [
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.35), rightHand: Offset(0.68, 0.35), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.28), leftHand: Offset(0.28, 0.10), rightHand: Offset(0.72, 0.10), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 1.60),
      ],
      'ex_shoulder_002': [
        PoseFrame(head: standHead, leftHand: Offset(0.35, 0.55), rightHand: Offset(0.65, 0.55), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.10, 0.45), rightHand: Offset(0.90, 0.45), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_shoulder_003': [
        PoseFrame(head: Offset(0.50, 0.45), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 0.60),
        PoseFrame(head: Offset(0.50, 0.45), leftHand: Offset(0.08, 0.50), rightHand: Offset(0.92, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 0.60),
      ],
      'ex_shoulder_004': [
        PoseFrame(head: standHead, leftHand: Offset(0.38, 0.58), rightHand: Offset(0.62, 0.58), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.30, 0.28), rightHand: Offset(0.70, 0.28), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_shoulder_005': [
        PoseFrame(head: standHead, leftHand: Offset(0.33, 0.38), rightHand: Offset(0.67, 0.38), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.28), leftHand: Offset(0.28, 0.12), rightHand: Offset(0.72, 0.12), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 1.60),
      ],

      // ====================================================================
      // PUSH GROUP — Arms (5)
      // ====================================================================
      'ex_arms_001': [
        PoseFrame(head: standHead, leftHand: Offset(0.35, 0.62), rightHand: Offset(0.65, 0.62), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.38), rightHand: Offset(0.72, 0.38), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_arms_002': [
        PoseFrame(head: Offset(0.50, 0.40), leftHand: Offset(0.42, 0.70), rightHand: Offset(0.56, 0.42), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.10),
        PoseFrame(head: Offset(0.50, 0.40), leftHand: Offset(0.30, 0.32), rightHand: Offset(0.56, 0.42), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.10),
      ],
      'ex_arms_003': [
        PoseFrame(head: standHead, leftHand: Offset(0.33, 0.62), rightHand: Offset(0.67, 0.62), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.26, 0.38), rightHand: Offset(0.74, 0.38), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_arms_004': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.52),
        PoseFrame(head: Offset(0.50, 0.50), leftHand: Offset(0.28, 0.68), rightHand: Offset(0.72, 0.68), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.35),
      ],
      'ex_arms_005': [
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.25, 0.38), rightHand: Offset(0.75, 0.38), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.00),
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.15, 0.48), rightHand: Offset(0.85, 0.48), leftFoot: Offset(0.38, 0.92), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.00),
      ],

      // ====================================================================
      // PLANK GROUP (10)
      // ====================================================================
      'ex_core_001': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
      ],
      'ex_core_010': [
        PoseFrame(head: Offset(0.58, 0.40), leftHand: Offset(0.38, 0.55), rightHand: Offset(0.82, 0.30), leftFoot: Offset(0.55, 0.88), rightFoot: Offset(0.55, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.58, 0.40), leftHand: Offset(0.38, 0.55), rightHand: Offset(0.82, 0.30), leftFoot: Offset(0.55, 0.88), rightFoot: Offset(0.55, 0.88), torsoAngle: 0.22),
      ],
      'ex_core_011': [
        PoseFrame(head: Offset(0.50, 0.50), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.80),
        PoseFrame(head: Offset(0.50, 0.50), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.80),
      ],
      'ex_core_012': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.55, 0.48), rightHand: Offset(0.55, 0.48), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
      ],
      'ex_core_013': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.78), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
      ],
      'ex_core_014': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.38, 0.82), rightFoot: Offset(0.62, 0.92), torsoAngle: 0.30),
      ],
      'ex_core_015': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.45), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.48, 0.82), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.35),
      ],
      'ex_core_016': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.40, 0.38), leftHand: Offset(0.22, 0.52), rightHand: Offset(0.62, 0.50), leftFoot: Offset(0.30, 0.88), rightFoot: Offset(0.50, 0.88), torsoAngle: 0.22),
      ],
      'ex_core_017': [
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.70),
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.70),
      ],
      'ex_core_018': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.08, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
      ],

      // ====================================================================
      // LUNGE GROUP (7)
      // ====================================================================
      'ex_legs_013': [
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.52), rightHand: Offset(0.72, 0.48), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.30), leftHand: Offset(0.22, 0.65), rightHand: Offset(0.78, 0.52), leftFoot: Offset(0.42, 0.88), rightFoot: Offset(0.55, 0.80), torsoAngle: 1.40),
      ],
      'ex_legs_014': [
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.50), rightHand: Offset(0.68, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.28, 0.68), rightHand: Offset(0.85, 0.52), leftFoot: Offset(0.20, 0.88), rightFoot: Offset(0.70, 0.88), torsoAngle: 1.25),
      ],
      'ex_legs_015': [
        PoseFrame(head: standHead, leftHand: Offset(0.30, 0.50), rightHand: Offset(0.70, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.32), leftHand: Offset(0.22, 0.60), rightHand: Offset(0.80, 0.55), leftFoot: Offset(0.30, 0.88), rightFoot: Offset(0.60, 0.78), torsoAngle: 1.38),
      ],
      'ex_legs_016': [
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.52), rightHand: Offset(0.68, 0.48), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.30), leftHand: Offset(0.18, 0.65), rightHand: Offset(0.78, 0.50), leftFoot: Offset(0.25, 0.88), rightFoot: Offset(0.58, 0.82), torsoAngle: 1.42),
      ],
      'ex_legs_017': [
        PoseFrame(head: Offset(0.50, 0.40), leftHand: Offset(0.22, 0.60), rightHand: Offset(0.78, 0.60), leftFoot: Offset(0.28, 0.88), rightFoot: Offset(0.58, 0.80), torsoAngle: 1.30),
        PoseFrame(head: Offset(0.50, 0.10), leftHand: Offset(0.08, 0.18), rightHand: Offset(0.92, 0.18), leftFoot: Offset(0.25, 0.54), rightFoot: Offset(0.62, 0.60), torsoAngle: 1.70),
      ],
      'ex_legs_018': [
        PoseFrame(head: Offset(0.50, 0.32), leftHand: Offset(0.22, 0.65), rightHand: Offset(0.78, 0.55), leftFoot: Offset(0.28, 0.88), rightFoot: Offset(0.58, 0.80), torsoAngle: 1.38),
        PoseFrame(head: Offset(0.50, 0.32), leftHand: Offset(0.75, 0.52), rightHand: Offset(0.22, 0.68), leftFoot: Offset(0.28, 0.88), rightFoot: Offset(0.58, 0.80), torsoAngle: 1.38),
      ],
      'ex_legs_019': [
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.20), rightHand: Offset(0.72, 0.20), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.32), leftHand: Offset(0.22, 0.18), rightHand: Offset(0.78, 0.18), leftFoot: Offset(0.28, 0.88), rightFoot: Offset(0.58, 0.80), torsoAngle: 1.40),
      ],

      // ====================================================================
      // JUMP GROUP (11)
      // ====================================================================
      'ex_fullbody_001': [
        PoseFrame(head: Offset(0.50, 0.65), leftHand: Offset(0.30, 0.72), rightHand: Offset(0.70, 0.72), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 0.30),
        PoseFrame(head: Offset(0.50, 0.08), leftHand: Offset(0.08, 0.08), rightHand: Offset(0.92, 0.08), leftFoot: Offset(0.30, 0.48), rightFoot: Offset(0.70, 0.48), torsoAngle: 1.70),
      ],
      'ex_fullbody_002': [
        PoseFrame(head: standHead, leftHand: Offset(0.35, 0.55), rightHand: Offset(0.65, 0.55), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.22), leftHand: Offset(0.10, 0.18), rightHand: Offset(0.90, 0.18), leftFoot: Offset(0.20, 0.88), rightFoot: Offset(0.80, 0.88), torsoAngle: 1.62),
      ],
      'ex_fullbody_003': [
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.55), rightHand: Offset(0.72, 0.55), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.22), leftHand: Offset(0.25, 0.55), rightHand: Offset(0.75, 0.55), leftFoot: Offset(0.38, 0.60), rightFoot: Offset(0.62, 0.60), torsoAngle: 1.62),
      ],
      'ex_fullbody_004': [
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.50), rightHand: Offset(0.68, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.26), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: Offset(0.35, 0.72), rightFoot: Offset(0.65, 0.72), torsoAngle: 1.60),
      ],
      'ex_fullbody_005': [
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.20, 0.20), rightHand: Offset(0.80, 0.20), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 1.25),
        PoseFrame(head: Offset(0.50, 0.20), leftHand: Offset(0.12, 0.10), rightHand: Offset(0.88, 0.10), leftFoot: Offset(0.22, 0.58), rightFoot: Offset(0.78, 0.58), torsoAngle: 1.60),
      ],
      'ex_fullbody_006': [
        PoseFrame(head: Offset(0.50, 0.40), leftHand: Offset(0.18, 0.22), rightHand: Offset(0.82, 0.22), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 1.30),
        PoseFrame(head: Offset(0.50, 0.18), leftHand: Offset(0.15, 0.10), rightHand: Offset(0.85, 0.10), leftFoot: Offset(0.38, 0.48), rightFoot: Offset(0.62, 0.48), torsoAngle: 1.68),
      ],
      'ex_fullbody_007': [
        PoseFrame(head: standHead, leftHand: Offset(0.35, 0.60), rightHand: Offset(0.65, 0.60), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.20), leftHand: Offset(0.38, 0.65), rightHand: Offset(0.62, 0.65), leftFoot: Offset(0.38, 0.55), rightFoot: Offset(0.62, 0.55), torsoAngle: 1.60),
      ],
      'ex_fullbody_008': [
        PoseFrame(head: standHead, leftHand: Offset(0.30, 0.52), rightHand: Offset(0.70, 0.52), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.55, 0.28), leftHand: Offset(0.15, 0.15), rightHand: Offset(0.85, 0.15), leftFoot: Offset(0.45, 0.82), rightFoot: Offset(0.68, 0.60), torsoAngle: 1.55),
      ],
      'ex_fullbody_009': [
        PoseFrame(head: standHead, leftHand: Offset(0.35, 0.55), rightHand: Offset(0.65, 0.55), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.10), leftHand: Offset(0.08, 0.12), rightHand: Offset(0.92, 0.12), leftFoot: Offset(0.25, 0.60), rightFoot: Offset(0.75, 0.60), torsoAngle: 1.70),
      ],
      'ex_fullbody_010': [
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.52), rightHand: Offset(0.68, 0.52), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.05), leftHand: Offset(0.38, 0.40), rightHand: Offset(0.62, 0.40), leftFoot: Offset(0.38, 0.48), rightFoot: Offset(0.62, 0.48), torsoAngle: 1.72),
      ],
      'ex_fullbody_011': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.28, 0.88), rightFoot: Offset(0.72, 0.88), torsoAngle: 0.22),
      ],

      // ====================================================================
      // MOBILITY GROUP (12)
      // ====================================================================
      'ex_mobility_001': [
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.28, 0.65), rightHand: Offset(0.72, 0.65), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.55),
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.28, 0.65), rightHand: Offset(0.72, 0.65), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 1.10),
      ],
      'ex_mobility_002': [
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.18, 0.58), rightHand: Offset(0.82, 0.58), leftFoot: Offset(0.42, 0.88), rightFoot: Offset(0.58, 0.88), torsoAngle: 0.40),
        PoseFrame(head: Offset(0.50, 0.58), leftHand: Offset(0.15, 0.55), rightHand: Offset(0.85, 0.55), leftFoot: Offset(0.42, 0.88), rightFoot: Offset(0.58, 0.88), torsoAngle: 0.30),
      ],
      'ex_mobility_003': [
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.50), rightHand: Offset(0.68, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.68), leftHand: Offset(0.35, 0.85), rightHand: Offset(0.65, 0.85), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.05),
      ],
      'ex_mobility_004': [
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.38, 0.70), rightHand: Offset(0.62, 0.70), leftFoot: Offset(0.42, 0.88), rightFoot: Offset(0.58, 0.88), torsoAngle: 0.50),
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.38, 0.70), rightHand: Offset(0.62, 0.70), leftFoot: Offset(0.42, 0.78), rightFoot: Offset(0.58, 0.88), torsoAngle: 0.50),
      ],
      'ex_mobility_005': [
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.35, 0.68), rightHand: Offset(0.65, 0.68), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.60),
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.78, 0.65), rightHand: Offset(0.22, 0.68), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.60),
      ],
      'ex_mobility_006': [
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.28, 0.65), rightHand: Offset(0.72, 0.65), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.55),
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.10, 0.52), rightHand: Offset(0.70, 0.58), leftFoot: Offset(0.42, 0.78), rightFoot: Offset(0.58, 0.88), torsoAngle: 0.55),
      ],
      'ex_mobility_007': [
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.42, 0.88), rightFoot: Offset(0.58, 0.88), torsoAngle: 0.55),
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.20, 0.78), rightFoot: Offset(0.58, 0.88), torsoAngle: 0.55),
      ],
      'ex_mobility_008': [
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.38, 0.68), rightHand: Offset(0.62, 0.68), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 0.90),
        PoseFrame(head: Offset(0.50, 0.50), leftHand: Offset(0.38, 0.68), rightHand: Offset(0.62, 0.68), leftFoot: Offset(0.30, 0.88), rightFoot: Offset(0.70, 0.88), torsoAngle: 0.95),
      ],
      'ex_mobility_009': [
        PoseFrame(head: standHead, leftHand: Offset(0.35, 0.52), rightHand: Offset(0.65, 0.52), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.10, 0.22), rightHand: Offset(0.90, 0.22), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_mobility_010': [
        PoseFrame(head: Offset(0.50, 0.25), leftHand: Offset(0.32, 0.50), rightHand: Offset(0.68, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.45, 0.22), leftHand: Offset(0.32, 0.50), rightHand: Offset(0.68, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_mobility_011': [
        PoseFrame(head: standHead, leftHand: Offset(0.30, 0.50), rightHand: Offset(0.70, 0.50), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.30, 0.35), rightHand: Offset(0.70, 0.65), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_mobility_012': [
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.52), rightHand: Offset(0.68, 0.52), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.40, 0.28), leftHand: Offset(0.18, 0.68), rightHand: Offset(0.82, 0.48), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 1.30),
      ],

      // ====================================================================
      // BACK GROUP (5)
      // ====================================================================
      'ex_back_001': [
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.08), rightHand: Offset(0.72, 0.08), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.28), leftHand: Offset(0.22, 0.30), rightHand: Offset(0.78, 0.30), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 1.52),
      ],
      'ex_back_002': [
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.52), rightHand: Offset(0.68, 0.52), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.38, 0.72), rightHand: Offset(0.62, 0.72), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 0.40),
      ],
      'ex_back_003': [
        PoseFrame(head: Offset(0.50, 0.35), leftHand: Offset(0.10, 0.42), rightHand: Offset(0.90, 0.42), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.15),
        PoseFrame(head: Offset(0.50, 0.35), leftHand: Offset(0.18, 0.38), rightHand: Offset(0.82, 0.38), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.15),
      ],
      'ex_back_004': [
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 0.65),
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.10, 0.48), rightHand: Offset(0.90, 0.48), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: 0.65),
      ],
      'ex_back_005': [
        PoseFrame(head: standHead, leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: Offset(0.50, 0.58), leftHand: Offset(0.32, 0.82), rightHand: Offset(0.68, 0.82), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.25),
      ],

      // ====================================================================
      // CORE GROUP (8)
      // ====================================================================
      'ex_core_002': [
        PoseFrame(head: Offset(0.50, 0.58), leftHand: Offset(0.35, 0.42), rightHand: Offset(0.65, 0.42), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.35),
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.35, 0.42), rightHand: Offset(0.65, 0.42), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.55),
      ],
      'ex_core_003': [
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.50),
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.32, 0.72), rightHand: Offset(0.68, 0.72), leftFoot: Offset(0.40, 0.62), rightFoot: Offset(0.60, 0.62), torsoAngle: 0.65),
      ],
      'ex_core_004': [
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.32, 0.62), rightHand: Offset(0.68, 0.62), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.70),
        PoseFrame(head: Offset(0.50, 0.48), leftHand: Offset(0.72, 0.58), rightHand: Offset(0.28, 0.55), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.70),
      ],
      'ex_core_005': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.28, 0.50), rightHand: Offset(0.72, 0.50), leftFoot: Offset(0.32, 0.82), rightFoot: Offset(0.42, 0.88), torsoAngle: 0.25),
      ],
      'ex_core_006': [
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.35, 0.42), rightHand: Offset(0.65, 0.42), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.45),
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.35, 0.42), rightHand: Offset(0.65, 0.42), leftFoot: Offset(0.50, 0.82), rightFoot: Offset(0.38, 0.78), torsoAngle: 0.45),
      ],
      'ex_core_007': [
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.35, 0.72), rightHand: Offset(0.65, 0.72), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.55),
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.35, 0.72), rightHand: Offset(0.65, 0.72), leftFoot: Offset(0.40, 0.72), rightFoot: Offset(0.60, 0.82), torsoAngle: 0.55),
      ],
      'ex_core_008': [
        PoseFrame(head: Offset(0.50, 0.55), leftHand: Offset(0.38, 0.72), rightHand: Offset(0.62, 0.72), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.50),
        PoseFrame(head: Offset(0.50, 0.45), leftHand: Offset(0.38, 0.72), rightHand: Offset(0.62, 0.72), leftFoot: Offset(0.50, 0.78), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.62),
      ],
      'ex_core_009': [
        PoseFrame(head: Offset(0.50, 0.38), leftHand: Offset(0.25, 0.55), rightHand: Offset(0.75, 0.55), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.22),
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.43, 0.50), rightHand: Offset(0.57, 0.50), leftFoot: Offset(0.40, 0.88), rightFoot: Offset(0.60, 0.88), torsoAngle: 0.30),
      ],

      // ====================================================================
      // FULL BODY GROUP (4)
      // ====================================================================
      'ex_fullbody_012': [
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.30, 0.38), rightHand: Offset(0.70, 0.38), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.70),
        PoseFrame(head: Offset(0.50, 0.22), leftHand: Offset(0.25, 0.10), rightHand: Offset(0.75, 0.10), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 1.62),
      ],
      'ex_fullbody_013': [
        PoseFrame(head: Offset(0.50, 0.52), leftHand: Offset(0.30, 0.72), rightHand: Offset(0.70, 0.72), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.55),
        PoseFrame(head: Offset(0.50, 0.18), leftHand: Offset(0.22, 0.10), rightHand: Offset(0.78, 0.10), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 1.65),
      ],
      'ex_fullbody_014': [
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 1.00),
        PoseFrame(head: Offset(0.50, 0.28), leftHand: Offset(0.28, 0.72), rightHand: Offset(0.72, 0.72), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 1.20),
      ],
      'ex_fullbody_015': [
        PoseFrame(head: Offset(0.50, 0.58), leftHand: Offset(0.32, 0.75), rightHand: Offset(0.68, 0.75), leftFoot: Offset(0.40, 0.92), rightFoot: Offset(0.55, 0.92), torsoAngle: 0.20),
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.32, 0.75), rightHand: Offset(0.68, 0.75), leftFoot: Offset(0.42, 0.72), rightFoot: Offset(0.55, 0.92), torsoAngle: 0.30),
      ],

      // ====================================================================
      // ARMS GROUP (3)
      // ====================================================================
      'ex_arms_006': [
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.70, 0.55), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.60),
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.30, 0.55), rightHand: Offset(0.85, 0.70), leftFoot: Offset(0.35, 0.88), rightFoot: Offset(0.65, 0.88), torsoAngle: 0.60),
      ],
      'ex_arms_007': [
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.55), rightHand: Offset(0.72, 0.55), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.28, 0.25), rightHand: Offset(0.72, 0.25), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
      'ex_arms_008': [
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.38, 0.68), rightHand: Offset(0.62, 0.68), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.00),
        PoseFrame(head: Offset(0.50, 0.42), leftHand: Offset(0.35, 0.62), rightHand: Offset(0.65, 0.62), leftFoot: Offset(0.38, 0.88), rightFoot: Offset(0.62, 0.88), torsoAngle: 1.00),
      ],

      // ====================================================================
      // FALLBACK
      // ====================================================================
      'fallback': [
        PoseFrame(head: standHead, leftHand: standLeftHand, rightHand: standRightHand, leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
        PoseFrame(head: standHead, leftHand: Offset(0.32, 0.48), rightHand: Offset(0.68, 0.48), leftFoot: standLeftFoot, rightFoot: standRightFoot, torsoAngle: standTorso),
      ],
    };
  }

  static List<PoseFrame>? getPoses(String exerciseId) {
    return poses[exerciseId] ?? poses['fallback'];
  }

  static bool hasPose(String exerciseId) {
    return poses.containsKey(exerciseId);
  }
}
