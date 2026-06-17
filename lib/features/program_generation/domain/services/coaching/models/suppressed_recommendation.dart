import 'recommendation_type.dart';

class SuppressedRecommendation {
  final RecommendationType type;
  final String? targetId;
  final String id;
  final String reason;

  const SuppressedRecommendation({
    required this.type,
    this.targetId,
    required this.id,
    required this.reason,
  });
}
