import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class ConsistencySignalEvaluator extends SignalEvaluator {
  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.completionRate >= 0.6) return [];
    if (context.totalPlannedWorkouts < 4) return [];

    bool shouldTrigger = false;

    if (context.inactivityDays >= 5) {
      shouldTrigger = true;
    } else {
      final sessions = List.of(context.sessions)
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
      if (sessions.length >= 2) {
        final lastTwo = sessions.take(2);
        if (lastTwo.every((s) => !s.isCompleted)) {
          shouldTrigger = true;
        }
      }
    }

    if (!shouldTrigger) return [];

    return [
      const CoachingRecommendation(
        id: 'consistency_nudge',
        type: RecommendationType.consistency,
        title: 'Antrenman temponu dusurme',
        message: 'Son programinda tamamlanma oranin dustu. '
            'Daha kisa ve sik antrenmanlar deneyebilirsin.',
        priority: 1,
      ),
    ];
  }
}
