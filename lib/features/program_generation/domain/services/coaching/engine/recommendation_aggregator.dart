import '../coaching_recommendation.dart';
import '../models/evaluation_trace.dart';
import '../models/recommendation_cooldown.dart';
import '../models/recommendation_type.dart';
import '../models/suppressed_recommendation.dart';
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
    return aggregateWithDiagnostics(all).recommendations;
  }

  AggregationInternals aggregateWithDiagnostics(List<CoachingRecommendation> all) {
    final suppressed = <SuppressedRecommendation>[];

    final typeCounts = <RecommendationType, int>{};
    for (final rec in all) {
      typeCounts[rec.type] = (typeCounts[rec.type] ?? 0) + 1;
    }
    final traces = typeCounts.entries.map((e) =>
      EvaluationTrace(evaluatorId: e.key.name, produced: e.value)
    ).toList();

    final cooldownFiltered = <CoachingRecommendation>[];
    for (final rec in all) {
      if (memory.cooldowns.any((c) => !c.isExpired && c.matches(rec.type, rec.exerciseId))) {
        suppressed.add(SuppressedRecommendation(
          type: rec.type, targetId: rec.exerciseId, id: rec.id, reason: 'cooldown'));
      } else {
        cooldownFiltered.add(rec);
      }
    }

    final deduped = <String, CoachingRecommendation>{};
    for (final rec in cooldownFiltered) {
      final key = '${rec.type.name}_${rec.exerciseId ?? ''}';
      final existing = deduped[key];
      if (existing == null) {
        deduped[key] = rec;
      } else if (rec.priority < existing.priority) {
        suppressed.add(SuppressedRecommendation(
          type: existing.type, targetId: existing.exerciseId, id: existing.id, reason: 'duplicate'));
        deduped[key] = rec;
      } else {
        suppressed.add(SuppressedRecommendation(
          type: rec.type, targetId: rec.exerciseId, id: rec.id, reason: 'duplicate'));
      }
    }

    final sorted = deduped.values.toList()
      ..sort((a, b) {
        final typeCmp =
            (_priorityOrder[a.type] ?? 99).compareTo(_priorityOrder[b.type] ?? 99);
        if (typeCmp != 0) return typeCmp;
        final priCmp = a.priority.compareTo(b.priority);
        if (priCmp != 0) return priCmp;
        return (a.exerciseId ?? '').compareTo(b.exerciseId ?? '');
      });

    final finalRecs = <CoachingRecommendation>[];
    for (var i = 0; i < sorted.length; i++) {
      if (i < maxRecommendations) {
        finalRecs.add(sorted[i]);
      } else {
        suppressed.add(SuppressedRecommendation(
          type: sorted[i].type, targetId: sorted[i].exerciseId, id: sorted[i].id, reason: 'cap'));
      }
    }

    final suppressedByType = <String, int>{};
    for (final s in suppressed) {
      suppressedByType[s.type.name] =
          (suppressedByType[s.type.name] ?? 0) + 1;
    }
    final updatedTraces = traces
        .map((t) =>
            t.copyWithSuppressed(suppressedByType[t.evaluatorId] ?? 0))
        .toList();

    return AggregationInternals(
        recommendations: finalRecs,
        suppressed: suppressed,
        traces: updatedTraces);
  }

  List<RecommendationCooldown> cleanExpiredCooldowns() {
    return memory.cooldowns.where((c) => c.isExpired).toList();
  }
}

class AggregationInternals {
  final List<CoachingRecommendation> recommendations;
  final List<SuppressedRecommendation> suppressed;
  final List<EvaluationTrace> traces;

  const AggregationInternals({
    required this.recommendations,
    required this.suppressed,
    required this.traces,
  });
}
