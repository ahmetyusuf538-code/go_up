import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/movement_engine/domain/models/pose2d.dart';
import 'package:go_up/features/movement_engine/domain/models/movement_params.dart';
import 'package:go_up/features/movement_engine/domain/models/movement_phase.dart';
import 'package:go_up/features/movement_engine/domain/easing.dart';
import 'package:go_up/features/movement_engine/templates/squat_template.dart';
import 'package:go_up/features/movement_engine/templates/lunge_template.dart';
import 'package:go_up/features/movement_engine/templates/push_template.dart';
import 'package:go_up/features/movement_engine/templates/plank_template.dart';
import 'package:go_up/features/movement_engine/templates/jump_template.dart';
import 'package:go_up/features/movement_engine/templates/mobility_template.dart';

void main() {
  final params = const MovementParams(intensity: 0.7, width: 0.6, depth: 0.8, asymmetry: 0.3, tempo: 1.0);
  final templates = {
    'squat': SquatTemplate(),
    'lunge': LungeTemplate(),
    'push': PushTemplate(),
    'plank': PlankTemplate(),
    'jump': JumpTemplate(),
    'mobility': MobilityTemplate(),
  };

  bool isValidPose(Pose2D pose) {
    final fields = [
      pose.headX, pose.headY, pose.shoulderWidth, pose.hipHeight, pose.spineCurve,
      pose.leftShoulderAngle, pose.leftElbowAngle, pose.rightShoulderAngle, pose.rightElbowAngle,
      pose.leftHipAngle, pose.leftKneeAngle, pose.rightHipAngle, pose.rightKneeAngle,
    ];
    return fields.every((v) => v.isFinite && !v.isNaN);
  }

  group('Determinism', () {
    for (final entry in templates.entries) {
      test('${entry.key}: same input produces identical Pose2D', () {
        for (double t = 0; t <= 1.0; t += 0.1) {
          final p1 = entry.value.frontPose(t, params);
          final p2 = entry.value.frontPose(t, params);
          expect(p1, equals(p2));
          final s1 = entry.value.sidePose(t, params);
          final s2 = entry.value.sidePose(t, params);
          expect(s1, equals(s2));
        }
      });
    }
  });

  group('Boundary', () {
    for (final entry in templates.entries) {
      test('${entry.key}: t=0 and t=1 produce valid poses', () {
        expect(isValidPose(entry.value.frontPose(0, params)), true);
        expect(isValidPose(entry.value.frontPose(1, params)), true);
        expect(isValidPose(entry.value.sidePose(0, params)), true);
        expect(isValidPose(entry.value.sidePose(1, params)), true);
      });
    }
  });

  group('Smoothness', () {
    for (final entry in templates.entries) {
      test('${entry.key}: pose changes continuously as t increases', () {
        final poses = <Pose2D>[];
        for (double t = 0; t <= 1.0; t += 0.05) {
          poses.add(entry.value.frontPose(t, params));
        }
        if (entry.key != 'plank') {
          var hasChange = false;
          for (int i = 1; i < poses.length; i++) {
            if (poses[i] != poses[i - 1]) {
              hasChange = true;
              break;
            }
          }
          expect(hasChange, true, reason: '${entry.key} should produce varying poses over time');
        }
      });
    }
  });

  group('Phase Mapping', () {
    for (final entry in templates.entries) {
      test('${entry.key}: phase detection on linear t', () {
        var prevPhase = entry.value.phase(0);
        for (double t = 0.01; t <= 1.0; t += 0.01) {
          final phase = entry.value.phase(t);
          expect(phase.index, greaterThanOrEqualTo(prevPhase.index));
          prevPhase = phase;
        }
        expect(entry.value.phase(1.0), MovementPhase.end);
      });
    }
  });

  group('Specific Phase Values', () {
    test('start phase at t=0', () {
      expect(SquatTemplate().phase(0), MovementPhase.start);
    });
    test('eccentric phase near t=0.25', () {
      expect(SquatTemplate().phase(0.25), MovementPhase.eccentric);
    });
    test('hold phase at t=0.5', () {
      expect(SquatTemplate().phase(0.5), MovementPhase.hold);
    });
    test('concentric phase near t=0.75', () {
      expect(SquatTemplate().phase(0.75), MovementPhase.concentric);
    });
    test('end phase at t=1.0', () {
      expect(SquatTemplate().phase(1.0), MovementPhase.end);
    });
  });

  group('Constraints', () {
    test('plank enforces spineCurve constraint', () {
      final plank = PlankTemplate();
      final constraints = plank.constraints();
      expect(constraints.containsKey('spineCurve'), true);
      for (double t = 0; t <= 1.0; t += 0.1) {
        final pose = plank.frontPose(t, params);
        expect(pose.spineCurve.abs(), lessThanOrEqualTo(constraints['spineCurve']!));
      }
    });
  });

  group('Easing', () {
    test('SquatTemplate uses cubic ease-in-out (default)', () {
      final t = SquatTemplate();
      expect(t.ease(0.5), closeTo(0.5, 0.01));
      expect(t.ease(0.1), closeTo(cubicEaseInOut(0.1), 0.001));
    });

    test('PlankTemplate uses sinusoidal', () {
      final t = PlankTemplate();
      expect(t.ease(0.5), closeTo(1.0, 0.01));
      expect(t.ease(0.25), closeTo(0.707, 0.01));
    });

    test('JumpTemplate uses cubicEaseOut', () {
      final t = JumpTemplate();
      expect(t.ease(0.5), closeTo(0.875, 0.01));
    });

    test('MobilityTemplate uses linear', () {
      final t = MobilityTemplate();
      expect(t.ease(0.3), closeTo(0.3, 0.001));
      expect(t.ease(0.7), closeTo(0.7, 0.001));
    });
  });

  group('Lunge asymmetry', () {
    test('asymmetry > 0 amplifies left and reduces right leg angles', () {
      final t = LungeTemplate();
      final asymmetric = const MovementParams(intensity: 0.5, width: 0.5, depth: 0.7, asymmetry: 0.8, tempo: 1.0);
      final symmetric = const MovementParams(intensity: 0.5, width: 0.5, depth: 0.7, asymmetry: 0.0, tempo: 1.0);

      final asymPose = t.frontPose(0.5, asymmetric);
      final symPose = t.frontPose(0.5, symmetric);

      // With asymmetry: left != right
      expect(asymPose.leftKneeAngle, isNot(equals(asymPose.rightKneeAngle)));
      // Asymmetry amplifies the dominant (left) side
      expect(asymPose.leftKneeAngle, greaterThan(symPose.leftKneeAngle));
      // Asymmetry reduces the non-dominant (right) side
      expect(asymPose.rightKneeAngle, lessThan(symPose.rightKneeAngle));
    });
  });

  group('Easing math functions', () {
    test('cubicEaseInOut edges', () {
      expect(cubicEaseInOut(0), closeTo(0, 0.001));
      expect(cubicEaseInOut(1), closeTo(1, 0.001));
      expect(cubicEaseInOut(0.5), closeTo(0.5, 0.01));
    });
    test('cubicEaseOut edges', () {
      expect(cubicEaseOut(0), closeTo(0, 0.001));
      expect(cubicEaseOut(1), closeTo(1, 0.001));
    });
    test('sinusoidal edges', () {
      expect(sinusoidal(0), closeTo(0, 0.001));
      expect(sinusoidal(0.5), closeTo(1, 0.001));
      expect(sinusoidal(1), closeTo(0, 0.001));
    });
    test('linear identity', () {
      expect(linear(0.3), closeTo(0.3, 0.001));
    });
  });
}
