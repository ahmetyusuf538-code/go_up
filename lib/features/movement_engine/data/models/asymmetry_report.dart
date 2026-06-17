class AsymmetryReport {
  final double kneeAsymmetry;
  final double hipAsymmetry;
  final double shoulderAsymmetry;
  final double elbowAsymmetry;
  final double overallScore;
  final String dominantSide;

  const AsymmetryReport({
    required this.kneeAsymmetry,
    required this.hipAsymmetry,
    required this.shoulderAsymmetry,
    required this.elbowAsymmetry,
    required this.overallScore,
    required this.dominantSide,
  });

  factory AsymmetryReport.balanced() => const AsymmetryReport(
        kneeAsymmetry: 0.0,
        hipAsymmetry: 0.0,
        shoulderAsymmetry: 0.0,
        elbowAsymmetry: 0.0,
        overallScore: 0.0,
        dominantSide: 'balanced',
      );
}
