import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/coaching_recommendation.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_cooldown.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart';

RecommendationAggregator _aggregatorWithCooldowns(
    List<RecommendationCooldown> cooldowns) {
  return RecommendationAggregator(
    memory: ProgramMemory(cooldowns: cooldowns),
  );
}

void main() {
  group('RecommendationAggregator', () {
    test('caps at maxRecommendations (3)', () {
      final aggregator = RecommendationAggregator(
        memory: const ProgramMemory(),
      );

      final recommendations = [
        const CoachingRecommendation(
          id: 'r1',
          type: RecommendationType.inactivity,
          title: 'T1',
          message: 'M1',
          priority: 1,
        ),
        const CoachingRecommendation(
          id: 'r2',
          type: RecommendationType.recovery,
          title: 'T2',
          message: 'M2',
          priority: 1,
        ),
        const CoachingRecommendation(
          id: 'r3',
          type: RecommendationType.plateau,
          title: 'T3',
          message: 'M3',
          priority: 1,
        ),
        const CoachingRecommendation(
          id: 'r4',
          type: RecommendationType.consistency,
          title: 'T4',
          message: 'M4',
          priority: 1,
        ),
      ];

      final result = aggregator.aggregate(recommendations);
      expect(result, hasLength(3));
    });

    test('deduplicates same type + exerciseId, keeping lower priority', () {
      final aggregator = RecommendationAggregator(
        memory: const ProgramMemory(),
      );

      final recommendations = [
        const CoachingRecommendation(
          id: 'dup_high_pri',
          type: RecommendationType.inactivity,
          title: 'Higher Priority',
          message: 'M',
          priority: 3,
        ),
        const CoachingRecommendation(
          id: 'dup_low_pri',
          type: RecommendationType.inactivity,
          title: 'Lower Priority',
          message: 'M',
          priority: 1,
        ),
      ];

      final result = aggregator.aggregate(recommendations);
      expect(result, hasLength(1));
      expect(result.first.id, 'dup_low_pri');
    });

    test('sorts correctly: inactivity first, then recovery, etc.', () {
      final aggregator = RecommendationAggregator(
        memory: const ProgramMemory(),
      );

      final recommendations = [
        const CoachingRecommendation(
          id: 'var1',
          type: RecommendationType.variety,
          title: 'Variety',
          message: 'M',
          priority: 2,
        ),
        const CoachingRecommendation(
          id: 'rec1',
          type: RecommendationType.recovery,
          title: 'Recovery',
          message: 'M',
          priority: 0,
        ),
        const CoachingRecommendation(
          id: 'in1',
          type: RecommendationType.inactivity,
          title: 'Inactivity',
          message: 'M',
          priority: 0,
        ),
      ];

      final result = aggregator.aggregate(recommendations);

      expect(result[0].type, RecommendationType.inactivity);
      expect(result[1].type, RecommendationType.recovery);
      expect(result[2].type, RecommendationType.variety);
    });

    test('empty input returns empty output', () {
      final aggregator = RecommendationAggregator(
        memory: const ProgramMemory(),
      );

      final result = aggregator.aggregate([]);
      expect(result, isEmpty);
    });

    test('filters by unexpired cooldowns', () {
      final aggregator = RecommendationAggregator(
        memory: ProgramMemory(
          cooldowns: [
            RecommendationCooldown(
              type: RecommendationType.inactivity,
              targetId: 'ex1',
              expiresAt: DateTime.now().add(const Duration(hours: 1)),
            ),
          ],
        ),
      );

      final recommendations = [
        const CoachingRecommendation(
          id: 'blocked',
          type: RecommendationType.inactivity,
          title: 'Blocked',
          message: 'M',
          priority: 1,
          exerciseId: 'ex1',
        ),
        const CoachingRecommendation(
          id: 'allowed',
          type: RecommendationType.inactivity,
          title: 'Allowed',
          message: 'M',
          priority: 1,
          exerciseId: 'ex2',
        ),
        const CoachingRecommendation(
          id: 'different_type',
          type: RecommendationType.recovery,
          title: 'Different Type',
          message: 'M',
          priority: 1,
          exerciseId: 'ex1',
        ),
      ];

      final result = aggregator.aggregate(recommendations);

      expect(result.any((r) => r.id == 'blocked'), isFalse);
      expect(result.any((r) => r.id == 'allowed'), isTrue);
      expect(result.any((r) => r.id == 'different_type'), isTrue);
    });

    test('cleanExpiredCooldowns returns expired cooldowns', () {
      final expiredCooldown = RecommendationCooldown(
        type: RecommendationType.inactivity,
        expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
      );
      final activeCooldown = RecommendationCooldown(
        type: RecommendationType.recovery,
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );

      final aggregator = RecommendationAggregator(
        memory: ProgramMemory(
          cooldowns: [expiredCooldown, activeCooldown],
        ),
      );

      final expired = aggregator.cleanExpiredCooldowns();
      expect(expired, hasLength(1));
      expect(expired.first.type, RecommendationType.inactivity);
    });
  });
}
