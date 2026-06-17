import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class RecoverySignalEvaluator extends SignalEvaluator {
  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.adaptations.length < 4) return [];

    int persistentHardCount = 0;

    for (final a in context.adaptations.values) {
      if (a.weightedDifficulty > 0.5 && a.totalUseCount >= 3) {
        persistentHardCount++;
      }
    }

    final persistentRatio =
        persistentHardCount / context.adaptations.length;

    if ((context.hardRatio > 0.4 && context.completionRate < 0.7) ||
        persistentRatio > 0.3) {
      return [
        const CoachingRecommendation(
          id: 'deload_recommended',
          type: RecommendationType.recovery,
          title: 'Recovery haftasi ister misin?',
          message:
              'Son programda zorlandigin goruluyor. Bir sonraki programina recovery haftasi eklemek toparlanmani hizlandirabilir.',
          priority: 2,
        ),
      ];
    }

    return [];
  }
}
