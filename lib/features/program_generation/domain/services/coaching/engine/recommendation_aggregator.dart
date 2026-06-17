import '../coaching_recommendation.dart';
import '../models/recommendation_cooldown.dart';
import '../models/recommendation_type.dart';
import '../program_memory.dart';

class RecommendationAggregator {
  static const int maxRecommendations = 3;

  static const Map<RecommendationType, int> _priorityOrder = {
    RecommendationType.inactivity: 0,
    RecommendationType.recovery: 1,
    RecommendationType.plateau: 2,
    RecommendationType.progression: 3,
    RecommendationType.replacement: 4,
    RecommendationType.consistency: 5,
    RecommendationType.variety: 6,
  };

  final ProgramMemory memory;

  RecommendationAggregator({required this.memory});

  List<CoachingRecommendation> aggregate(List<CoachingRecommendation> all) {
    if (all.isEmpty) return [];

    var filtered = all.where((rec) {
      return !memory.cooldowns.any((c) =>
          !c.isExpired && c.matches(rec.type, rec.exerciseId));
    }).toList();

    final deduped = <String, CoachingRecommendation>{};
    for (final rec in filtered) {
      final key = '${rec.type.name}_${rec.exerciseId ?? ''}';
      final existing = deduped[key];
      if (existing == null || rec.priority < existing.priority) {
        deduped[key] = rec;
      }
    }

    final sorted = deduped.values.toList()
      ..sort((a, b) {
        final priCmp = a.priority.compareTo(b.priority);
        if (priCmp != 0) return priCmp;
        final typeCmp =
            (_priorityOrder[a.type] ?? 99).compareTo(_priorityOrder[b.type] ?? 99);
        if (typeCmp != 0) return typeCmp;
        return (a.exerciseId ?? '').compareTo(b.exerciseId ?? '');
      });

    if (sorted.length > maxRecommendations) {
      return sorted.take(maxRecommendations).toList();
    }
    return sorted;
  }

  List<RecommendationCooldown> cleanExpiredCooldowns() {
    return memory.cooldowns.where((c) => c.isExpired).toList();
  }
}
