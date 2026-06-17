import 'models/recommendation_type.dart';

class CoachingRecommendation {
  final String id;
  final RecommendationType type;
  final String title;
  final String message;
  final int priority;
  final String? exerciseId;
  final String? replacementId;

  const CoachingRecommendation({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.priority = 1,
    this.exerciseId,
    this.replacementId,
  });

  @Deprecated('Use RecommendationType.progression instead')
  static const typeLevelUp = 'level_up';
  @Deprecated('Use RecommendationType.recovery instead')
  static const typeDeload = 'deload';
  @Deprecated('Use RecommendationType.replacement instead')
  static const typeReplace = 'replace';
  @Deprecated('Use RecommendationType.consistency instead')
  static const typeConsistency = 'consistency';
  @Deprecated('Use RecommendationType.variety instead')
  static const typeVariety = 'variety';
}
