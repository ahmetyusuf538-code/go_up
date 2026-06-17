import 'dart:math' as math;
import '../models/asymmetry_report.dart';

class AsymmetryCalculator {
  static double jointAsymmetry(double leftAngle, double rightAngle) {
    final double absDiff = (leftAngle - rightAngle).abs();
    final double maxVal = math.max(leftAngle.abs(), rightAngle.abs());
    if (maxVal < 0.001) return 0.0;
    return (absDiff / maxVal * 100).clamp(0.0, 100.0);
  }

  static AsymmetryReport analyzeInstantaneous({
    required double leftKnee,
    required double rightKnee,
    required double leftHip,
    required double rightHip,
    required double leftShoulder,
    required double rightShoulder,
    required double leftElbow,
    required double rightElbow,
  }) {
    final kneeAsym = jointAsymmetry(leftKnee, rightKnee);
    final hipAsym = jointAsymmetry(leftHip, rightHip);
    final shoulderAsym = jointAsymmetry(leftShoulder, rightShoulder);
    final elbowAsym = jointAsymmetry(leftElbow, rightElbow);
    final overall = (kneeAsym + hipAsym + shoulderAsym + elbowAsym) / 4.0;

    final leftSum = leftKnee + leftHip + leftShoulder + leftElbow;
    final rightSum = rightKnee + rightHip + rightShoulder + rightElbow;
    String dominant = 'balanced';
    if ((leftSum - rightSum).abs() > 0.5) {
      dominant = leftSum > rightSum ? 'left' : 'right';
    }

    return AsymmetryReport(
      kneeAsymmetry: kneeAsym,
      hipAsymmetry: hipAsym,
      shoulderAsymmetry: shoulderAsym,
      elbowAsymmetry: elbowAsym,
      overallScore: overall,
      dominantSide: dominant,
    );
  }

  static AsymmetryReport aggregatePeak(List<AsymmetryReport> frameReports) {
    if (frameReports.isEmpty) return AsymmetryReport.balanced();

    double maxKnee = 0.0, maxHip = 0.0, maxShoulder = 0.0, maxElbow = 0.0;
    int leftCount = 0, rightCount = 0;

    for (var report in frameReports) {
      maxKnee = math.max(maxKnee, report.kneeAsymmetry);
      maxHip = math.max(maxHip, report.hipAsymmetry);
      maxShoulder = math.max(maxShoulder, report.shoulderAsymmetry);
      maxElbow = math.max(maxElbow, report.elbowAsymmetry);
      if (report.dominantSide == 'left') leftCount++;
      if (report.dominantSide == 'right') rightCount++;
    }

    final peakOverall = (maxKnee + maxHip + maxShoulder + maxElbow) / 4.0;
    final dominantSide = leftCount == rightCount
        ? 'balanced'
        : (leftCount > rightCount ? 'left' : 'right');

    return AsymmetryReport(
      kneeAsymmetry: maxKnee,
      hipAsymmetry: maxHip,
      shoulderAsymmetry: maxShoulder,
      elbowAsymmetry: maxElbow,
      overallScore: peakOverall,
      dominantSide: dominantSide,
    );
  }
}
