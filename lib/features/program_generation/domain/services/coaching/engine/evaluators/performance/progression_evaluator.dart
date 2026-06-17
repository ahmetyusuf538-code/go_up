import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';
import '../../../../../../../../core/domain/enums.dart';

class ProgressionSignalEvaluator extends SignalEvaluator {
  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    final avgRate =
        (context.lastCompletionRate + context.secondLastCompletionRate) / 2;

    if (context.profile.experienceLevel == ExperienceLevel.beginner) {
      if (context.completedPrograms >= 3 && avgRate >= 0.8) {
        return [
          const CoachingRecommendation(
            id: 'advance_beginner_to_intermediate',
            type: RecommendationType.progression,
            title: 'Intermediate seviyeye gecmeye hazirsin',
            message:
                '3 programi yuksek tamamlanma oraniyla bitirdin. Deneyim seviyeni Intermediate yapmak ister misin?',
            priority: 2,
          ),
        ];
      }
    }

    if (context.profile.experienceLevel == ExperienceLevel.intermediate) {
      if (context.completedPrograms >= 5 && avgRate >= 0.8) {
        return [
          const CoachingRecommendation(
            id: 'advance_intermediate_to_advanced',
            type: RecommendationType.progression,
            title: 'Advanced seviyeye gecmeye hazirsin',
            message:
                '5 programi yuksek tamamlanma oraniyla bitirdin. Deneyim seviyeni Advanced yapmak ister misin?',
            priority: 2,
          ),
        ];
      }
    }

    return [];
  }
}
