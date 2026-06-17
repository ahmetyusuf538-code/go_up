import '../coaching_recommendation.dart';

class EvaluationResult {
  final List<CoachingRecommendation> recommendations;

  const EvaluationResult({required this.recommendations});

  const EvaluationResult.empty() : recommendations = const [];
}
