import '../coaching_recommendation.dart';
import 'evaluation_trace.dart';
import 'suppressed_recommendation.dart';

class EvaluationResult {
  final List<CoachingRecommendation> recommendations;
  final List<SuppressedRecommendation> suppressed;
  final List<EvaluationTrace> traces;

  const EvaluationResult({
    required this.recommendations,
    this.suppressed = const [],
    this.traces = const [],
  });

  const EvaluationResult.empty()
      : recommendations = const [],
        suppressed = const [],
        traces = const [];
}
