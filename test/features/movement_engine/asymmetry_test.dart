import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/movement_engine/data/helpers/asymmetry_calculator.dart';
import 'package:go_up/features/movement_engine/data/models/asymmetry_report.dart';

void main() {
  group('AsymmetryCalculator', () {
    test('perfectly balanced returns 0', () {
      expect(AsymmetryCalculator.jointAsymmetry(90.0, 90.0), 0.0);
    });

    test('fully asymmetric returns 100', () {
      expect(AsymmetryCalculator.jointAsymmetry(0.0, 90.0), 100.0);
    });

    test('moderate asymmetry', () {
      final asym = AsymmetryCalculator.jointAsymmetry(100.0, 90.0);
      expect(asym, closeTo(10.0, 0.1));
    });

    test('zero angles return 0', () {
      expect(AsymmetryCalculator.jointAsymmetry(0.0, 0.0), 0.0);
    });

    test('peak tracking isolates max values', () {
      final r1 = AsymmetryCalculator.analyzeInstantaneous(
        leftKnee: 90, rightKnee: 85, leftHip: 40, rightHip: 40,
        leftShoulder: 0, rightShoulder: 0, leftElbow: 0, rightElbow: 0,
      );
      final r2 = AsymmetryCalculator.analyzeInstantaneous(
        leftKnee: 90, rightKnee: 72, leftHip: 40, rightHip: 40,
        leftShoulder: 0, rightShoulder: 0, leftElbow: 0, rightElbow: 0,
      );
      final peak = AsymmetryCalculator.aggregatePeak([r1, r2]);
      expect(peak.kneeAsymmetry, closeTo(20.0, 0.1));
      expect(peak.dominantSide, 'left');
    });

    test('balanced report has all zeros', () {
      final r = AsymmetryReport.balanced();
      expect(r.overallScore, 0.0);
      expect(r.dominantSide, 'balanced');
    });
  });
}
