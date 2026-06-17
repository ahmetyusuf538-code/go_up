import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';

class InactivitySignalEvaluator extends SignalEvaluator {
  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    final days = context.inactivityDays;

    if (days < 7) return [];

    if (days >= 30) {
      return [
        const CoachingRecommendation(
          id: 'inactivity_very_strong',
          type: RecommendationType.inactivity,
          title: 'Uzun suredir antrenman yapmadin',
          message: '30 gundur hic antrenman yapmadin. '
              'Kucuk bir antrenmanla geri donus yapabilirsin.',
          priority: 3,
        ),
      ];
    }

    if (days >= 14) {
      return [
        const CoachingRecommendation(
          id: 'inactivity_strong',
          type: RecommendationType.inactivity,
          title: 'Antrenmanlara ara verdin',
          message: '2 haftadir antrenman yapmadin. '
              'Hafif bir programla baslayabilirsin.',
          priority: 2,
        ),
      ];
    }

    return [
      const CoachingRecommendation(
        id: 'inactivity_soft',
        type: RecommendationType.inactivity,
        title: 'Antrenmanini kacirdin',
        message: 'Son antrenmaninin uzerinden 1 hafta gecti. '
            'Programina geri donebilirsin.',
        priority: 1,
      ),
    ];
  }
}
