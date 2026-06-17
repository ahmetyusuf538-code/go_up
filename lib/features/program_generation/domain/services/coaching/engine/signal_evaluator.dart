import '../coaching_recommendation.dart';
import '../models/coaching_context.dart';

abstract class SignalEvaluator {
  List<CoachingRecommendation> evaluate(CoachingContext context);
}
