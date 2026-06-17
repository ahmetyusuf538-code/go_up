import '../coaching_recommendation.dart';
import '../models/coaching_context.dart';
import '../models/evaluation_result.dart';
import './recommendation_aggregator.dart';
import './signal_evaluator.dart';

class CoachingEngine {
  final List<SignalEvaluator> evaluators;
  final RecommendationAggregator aggregator;

  CoachingEngine({
    required this.evaluators,
    required this.aggregator,
  });

  EvaluationResult evaluate(CoachingContext context) {
    final allRecommendations = <CoachingRecommendation>[];
    for (final evaluator in evaluators) {
      allRecommendations.addAll(evaluator.evaluate(context));
    }
    final internals = aggregator.aggregateWithDiagnostics(allRecommendations);
    return EvaluationResult(
      recommendations: internals.recommendations,
      suppressed: internals.suppressed,
      traces: internals.traces,
    );
  }
}
