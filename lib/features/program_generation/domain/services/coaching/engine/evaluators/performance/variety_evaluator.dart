import '../../../coaching_recommendation.dart';
import '../../../models/coaching_context.dart';
import '../../../models/recommendation_type.dart';
import '../../signal_evaluator.dart';
import '../../../../../../../../core/domain/enums.dart';

class VarietySignalEvaluator extends SignalEvaluator {
  @override
  List<CoachingRecommendation> evaluate(CoachingContext context) {
    if (context.completedPrograms < 3) return [];

    final highUsageIds = <String>{};
    for (final entry in context.adaptations.entries) {
      if (entry.value.totalUseCount >= 3) {
        highUsageIds.add(entry.key);
      }
    }

    if (highUsageIds.isEmpty) return [];

    final patternCounts = <MovementPattern, int>{};

    for (final id in highUsageIds) {
      final pattern = _inferPattern(id);
      patternCounts[pattern] = (patternCounts[pattern] ?? 0) + 1;
    }

    final total = highUsageIds.length;
    final dominant = patternCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b);

    final dominantRatio = dominant.value / total;
    if (dominantRatio <= 0.7) return [];

    final pattern = dominant.key;

    final label = switch (pattern) {
      MovementPattern.push => 'itme (push)',
      MovementPattern.pull => 'cekme (pull)',
      MovementPattern.squat => 'squat',
      MovementPattern.hinge => 'hinge',
      MovementPattern.lunge => 'lunge',
      MovementPattern.carry => 'tasinma (carry)',
      MovementPattern.rotation => 'rotasyon',
      MovementPattern.core => 'core',
      MovementPattern.mobility => 'mobilite',
    };

    return [
      CoachingRecommendation(
        id: 'variety_pattern_${pattern.name}',
        type: RecommendationType.variety,
        title: 'Hareket cesitliligini artir',
        message:
            'Antrenmanlarinda $label hareketleri agirlikli. Farkli hareket desenlerini de programina ekleyerek daha dengeli gelisebilirsin.',
        priority: 0,
      ),
    ];
  }

  MovementPattern _inferPattern(String exerciseId) {
    final lower = exerciseId.toLowerCase();
    if (lower.contains('chest')) return MovementPattern.push;
    if (lower.contains('back') && !lower.contains('deadlift')) {
      return MovementPattern.pull;
    }
    if (lower.contains('squat') ||
        (lower.contains('legs') && lower.contains('press'))) {
      return MovementPattern.squat;
    }
    if (lower.contains('deadlift') || lower.contains('hinge')) {
      return MovementPattern.hinge;
    }
    if (lower.contains('lunge')) return MovementPattern.lunge;
    return MovementPattern.push;
  }
}
