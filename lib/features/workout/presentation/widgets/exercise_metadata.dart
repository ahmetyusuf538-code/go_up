class ExerciseMetadata {
  final String id;
  final int defaultSets;
  final int defaultReps;
  final int? defaultDurationSeconds;
  final String equipment;
  final int difficulty;

  const ExerciseMetadata({
    required this.id,
    this.defaultSets = 3,
    this.defaultReps = 0,
    this.defaultDurationSeconds,
    required this.equipment,
    required this.difficulty,
  });

  bool get isTimed => defaultDurationSeconds != null;
}

class ExerciseMetadataDatabase {
  static final Map<String, ExerciseMetadata> _data = {
    'ex_legs_001': const ExerciseMetadata(id: 'ex_legs_001', defaultSets: 3, defaultReps: 12, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_legs_002': const ExerciseMetadata(id: 'ex_legs_002', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_legs_003': const ExerciseMetadata(id: 'ex_legs_003', defaultSets: 3, defaultReps: 12, equipment: 'Makine', difficulty: 2),
    'ex_legs_004': const ExerciseMetadata(id: 'ex_legs_004', defaultSets: 3, defaultReps: 10, equipment: 'Bar', difficulty: 2),
    'ex_legs_005': const ExerciseMetadata(id: 'ex_legs_005', defaultSets: 4, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_legs_006': const ExerciseMetadata(id: 'ex_legs_006', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_legs_007': const ExerciseMetadata(id: 'ex_legs_007', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_008': const ExerciseMetadata(id: 'ex_legs_008', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_legs_009': const ExerciseMetadata(id: 'ex_legs_009', defaultSets: 3, defaultReps: 8, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_010': const ExerciseMetadata(id: 'ex_legs_010', defaultSets: 3, defaultReps: 12, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_011': const ExerciseMetadata(id: 'ex_legs_011', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_legs_012': const ExerciseMetadata(id: 'ex_legs_012', defaultSets: 3, defaultDurationSeconds: 45, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_013': const ExerciseMetadata(id: 'ex_legs_013', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_legs_014': const ExerciseMetadata(id: 'ex_legs_014', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_015': const ExerciseMetadata(id: 'ex_legs_015', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_016': const ExerciseMetadata(id: 'ex_legs_016', defaultSets: 3, defaultReps: 12, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_017': const ExerciseMetadata(id: 'ex_legs_017', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_legs_018': const ExerciseMetadata(id: 'ex_legs_018', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_legs_019': const ExerciseMetadata(id: 'ex_legs_019', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_chest_001': const ExerciseMetadata(id: 'ex_chest_001', defaultSets: 3, defaultReps: 12, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_chest_002': const ExerciseMetadata(id: 'ex_chest_002', defaultSets: 3, defaultReps: 10, equipment: 'Bar', difficulty: 2),
    'ex_chest_003': const ExerciseMetadata(id: 'ex_chest_003', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 2),
    'ex_chest_004': const ExerciseMetadata(id: 'ex_chest_004', defaultSets: 3, defaultReps: 10, equipment: 'Bar', difficulty: 2),
    'ex_chest_005': const ExerciseMetadata(id: 'ex_chest_005', defaultSets: 3, defaultReps: 10, equipment: 'Bar', difficulty: 3),
    'ex_back_001': const ExerciseMetadata(id: 'ex_back_001', defaultSets: 3, defaultReps: 8, equipment: 'Bar', difficulty: 3),
    'ex_back_002': const ExerciseMetadata(id: 'ex_back_002', defaultSets: 3, defaultReps: 10, equipment: 'Bar', difficulty: 2),
    'ex_back_003': const ExerciseMetadata(id: 'ex_back_003', defaultSets: 3, defaultReps: 12, equipment: 'Makine', difficulty: 2),
    'ex_back_004': const ExerciseMetadata(id: 'ex_back_004', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 2),
    'ex_back_005': const ExerciseMetadata(id: 'ex_back_005', defaultSets: 3, defaultReps: 8, equipment: 'Bar', difficulty: 3),
    'ex_shoulder_001': const ExerciseMetadata(id: 'ex_shoulder_001', defaultSets: 3, defaultReps: 10, equipment: 'Dambil', difficulty: 2),
    'ex_shoulder_002': const ExerciseMetadata(id: 'ex_shoulder_002', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 1),
    'ex_shoulder_003': const ExerciseMetadata(id: 'ex_shoulder_003', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 2),
    'ex_shoulder_004': const ExerciseMetadata(id: 'ex_shoulder_004', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 1),
    'ex_shoulder_005': const ExerciseMetadata(id: 'ex_shoulder_005', defaultSets: 3, defaultReps: 10, equipment: 'Dambil', difficulty: 2),
    'ex_arms_001': const ExerciseMetadata(id: 'ex_arms_001', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 1),
    'ex_arms_002': const ExerciseMetadata(id: 'ex_arms_002', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 1),
    'ex_arms_003': const ExerciseMetadata(id: 'ex_arms_003', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 1),
    'ex_arms_004': const ExerciseMetadata(id: 'ex_arms_004', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_arms_005': const ExerciseMetadata(id: 'ex_arms_005', defaultSets: 3, defaultReps: 10, equipment: 'Bar', difficulty: 2),
    'ex_arms_006': const ExerciseMetadata(id: 'ex_arms_006', defaultSets: 3, defaultReps: 12, equipment: 'Dambil', difficulty: 1),
    'ex_arms_007': const ExerciseMetadata(id: 'ex_arms_007', defaultSets: 3, defaultReps: 10, equipment: 'Bar', difficulty: 2),
    'ex_arms_008': const ExerciseMetadata(id: 'ex_arms_008', defaultSets: 3, defaultReps: 15, equipment: 'Dambil', difficulty: 1),
    'ex_core_001': const ExerciseMetadata(id: 'ex_core_001', defaultSets: 3, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_core_002': const ExerciseMetadata(id: 'ex_core_002', defaultSets: 3, defaultReps: 20, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_core_003': const ExerciseMetadata(id: 'ex_core_003', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_004': const ExerciseMetadata(id: 'ex_core_004', defaultSets: 3, defaultReps: 20, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_005': const ExerciseMetadata(id: 'ex_core_005', defaultSets: 3, defaultReps: 20, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_006': const ExerciseMetadata(id: 'ex_core_006', defaultSets: 3, defaultReps: 20, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_007': const ExerciseMetadata(id: 'ex_core_007', defaultSets: 3, defaultReps: 20, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_008': const ExerciseMetadata(id: 'ex_core_008', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_009': const ExerciseMetadata(id: 'ex_core_009', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_010': const ExerciseMetadata(id: 'ex_core_010', defaultSets: 3, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_core_011': const ExerciseMetadata(id: 'ex_core_011', defaultSets: 3, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_012': const ExerciseMetadata(id: 'ex_core_012', defaultSets: 3, defaultReps: 20, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_013': const ExerciseMetadata(id: 'ex_core_013', defaultSets: 3, defaultReps: 12, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_014': const ExerciseMetadata(id: 'ex_core_014', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_015': const ExerciseMetadata(id: 'ex_core_015', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_core_016': const ExerciseMetadata(id: 'ex_core_016', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_017': const ExerciseMetadata(id: 'ex_core_017', defaultSets: 3, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_core_018': const ExerciseMetadata(id: 'ex_core_018', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_fullbody_001': const ExerciseMetadata(id: 'ex_fullbody_001', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_fullbody_002': const ExerciseMetadata(id: 'ex_fullbody_002', defaultSets: 3, defaultReps: 30, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_fullbody_003': const ExerciseMetadata(id: 'ex_fullbody_003', defaultSets: 3, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_fullbody_004': const ExerciseMetadata(id: 'ex_fullbody_004', defaultSets: 3, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_fullbody_005': const ExerciseMetadata(id: 'ex_fullbody_005', defaultSets: 3, defaultReps: 8, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_fullbody_006': const ExerciseMetadata(id: 'ex_fullbody_006', defaultSets: 3, defaultReps: 8, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_fullbody_007': const ExerciseMetadata(id: 'ex_fullbody_007', defaultSets: 3, defaultDurationSeconds: 60, equipment: 'Ip', difficulty: 2),
    'ex_fullbody_008': const ExerciseMetadata(id: 'ex_fullbody_008', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_fullbody_009': const ExerciseMetadata(id: 'ex_fullbody_009', defaultSets: 3, defaultReps: 12, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_fullbody_010': const ExerciseMetadata(id: 'ex_fullbody_010', defaultSets: 3, defaultReps: 10, equipment: 'Vucut Agirligi', difficulty: 3),
    'ex_fullbody_011': const ExerciseMetadata(id: 'ex_fullbody_011', defaultSets: 3, defaultReps: 15, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_fullbody_012': const ExerciseMetadata(id: 'ex_fullbody_012', defaultSets: 3, defaultReps: 10, equipment: 'Dambil', difficulty: 3),
    'ex_fullbody_013': const ExerciseMetadata(id: 'ex_fullbody_013', defaultSets: 3, defaultReps: 8, equipment: 'Bar', difficulty: 3),
    'ex_fullbody_014': const ExerciseMetadata(id: 'ex_fullbody_014', defaultSets: 3, defaultReps: 15, equipment: 'Kettlebell', difficulty: 2),
    'ex_fullbody_015': const ExerciseMetadata(id: 'ex_fullbody_015', defaultSets: 3, defaultReps: 12, equipment: 'Vucut Agirligi', difficulty: 2),
    'ex_mobility_001': const ExerciseMetadata(id: 'ex_mobility_001', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Mat', difficulty: 1),
    'ex_mobility_002': const ExerciseMetadata(id: 'ex_mobility_002', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Mat', difficulty: 1),
    'ex_mobility_003': const ExerciseMetadata(id: 'ex_mobility_003', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Mat', difficulty: 1),
    'ex_mobility_004': const ExerciseMetadata(id: 'ex_mobility_004', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Mat', difficulty: 1),
    'ex_mobility_005': const ExerciseMetadata(id: 'ex_mobility_005', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Mat', difficulty: 1),
    'ex_mobility_006': const ExerciseMetadata(id: 'ex_mobility_006', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Mat', difficulty: 1),
    'ex_mobility_007': const ExerciseMetadata(id: 'ex_mobility_007', defaultSets: 1, defaultReps: 15, equipment: 'Mat', difficulty: 1),
    'ex_mobility_008': const ExerciseMetadata(id: 'ex_mobility_008', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Mat', difficulty: 1),
    'ex_mobility_009': const ExerciseMetadata(id: 'ex_mobility_009', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_mobility_010': const ExerciseMetadata(id: 'ex_mobility_010', defaultSets: 1, defaultDurationSeconds: 20, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_mobility_011': const ExerciseMetadata(id: 'ex_mobility_011', defaultSets: 1, defaultDurationSeconds: 30, equipment: 'Vucut Agirligi', difficulty: 1),
    'ex_mobility_012': const ExerciseMetadata(id: 'ex_mobility_012', defaultSets: 1, defaultDurationSeconds: 20, equipment: 'Vucut Agirligi', difficulty: 1),
  };

  static ExerciseMetadata? getMetadata(String exerciseId) {
    return _data[exerciseId] ?? _defaultMetadata(exerciseId);
  }

  static ExerciseMetadata _defaultMetadata(String exerciseId) {
    return ExerciseMetadata(
      id: exerciseId,
      defaultSets: 3,
      defaultReps: 12,
      equipment: 'Vucut Agirligi',
      difficulty: 2,
    );
  }
}
