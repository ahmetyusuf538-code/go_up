class CoachingRecommendation {
  final String id;
  final String type;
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

  static const typeLevelUp = 'level_up';
  static const typeDeload = 'deload';
  static const typeReplace = 'replace';
  static const typeConsistency = 'consistency';
  static const typeVariety = 'variety';
}
