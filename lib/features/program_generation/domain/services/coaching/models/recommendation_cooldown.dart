import 'recommendation_type.dart';

class RecommendationCooldown {
  final RecommendationType type;
  final String? targetId;
  final DateTime expiresAt;

  const RecommendationCooldown({
    required this.type,
    this.targetId,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool matches(RecommendationType otherType, String? otherTargetId) =>
      type == otherType && targetId == otherTargetId;

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'targetId': targetId,
        'expiresAt': expiresAt.toIso8601String(),
      };

  factory RecommendationCooldown.fromJson(Map<String, dynamic> json) =>
      RecommendationCooldown(
        type: RecommendationType.values.byName(json['type'] as String),
        targetId: json['targetId'] as String?,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
      );
}
