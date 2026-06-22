import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class PlateauSignalEvaluator extends SignalEvaluator {
  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.completionRate < 0.8) return [];
    if (context.completedPrograms < 2) return [];
    if (context.totalAdaptationEvents < 6) return [];
    if (context.hardRatio <= 0.3) return [];
    if (context.levelUpEligible) return [];

    return [
      const CoachingRecommendation(
        id: 'plateau_detected',
        type: RecommendationType.plateau,
        title: 'Ilerlemen yavaslamis olabilir',
        message:
            'Duzenli calisiyorsun ama bazi egzersizlerde hala zorlaniyorsun...',
        priority: 1,
      ),
    ];
  }
}
