class ProgramConfig {
  ProgramConfig._();

  static const int totalWeeks = 4;
  static const double weekProgression = 0.15;

  static const int minSets = 1;
  static const int maxSets = 6;

  static const int warmupCount = 5;
  static const int cooldownCount = 5;
  static const int warmupDurationSec = 15;
  static const String warmupReps = '30 sn';
  static const String cooldownReps = '30 sn';

  static String loseWeightReps = '12-15';
  static int loseWeightRest = 45;
  static String buildMuscleReps = '8-12';
  static int buildMuscleRest = 90;
  static String gainStrengthReps = '4-6';
  static int gainStrengthRest = 120;
  static String generalHealthReps = '10-15';
  static int generalHealthRest = 60;
  static String mobilityReps = '10-15';
  static int mobilityRest = 60;
  static String pelvicHealthReps = '10-15';
  static int pelvicHealthRest = 60;

  static int beginnerMaxDays = 3;
  static List<int> beginnerSetsRange = [2, 3];
  static int beginnerRest = 60;
  static int intermediateMaxDays = 5;
  static List<int> intermediateSetsRange = [3, 4];
  static int intermediateRest = 90;
  static int advancedMaxDays = 6;
  static List<int> advancedSetsRange = [4, 5];
  static int advancedRest = 120;

  static Map<int, int> maxExercisesByDuration = {
    20: 5, 30: 6, 45: 7, 60: 8, 90: 10,
  };
  static Map<int, int> maxSetsByDuration = {
    20: 2, 30: 3, 45: 4, 60: 5, 90: 5,
  };

  static Map<String, Map<String, List<String>>> splitTemplates = {
    'FULL_BODY': {
      '2': ['FULL_BODY', 'REST', 'FULL_BODY', 'REST', 'REST', 'REST', 'REST'],
      '3': ['FULL_BODY', 'REST', 'FULL_BODY', 'REST', 'FULL_BODY', 'REST', 'REST'],
    },
    'UPPER_LOWER': {
      '4': ['UPPER', 'LOWER', 'REST', 'UPPER', 'LOWER', 'REST', 'REST'],
    },
    'PUSH_PULL_LEGS': {
      '5': ['PUSH', 'PULL', 'LEGS', 'REST', 'UPPER', 'LOWER', 'REST'],
      '6': ['PUSH', 'PULL', 'LEGS', 'PUSH', 'PULL', 'LEGS', 'REST'],
    },
  };

  static Map<String, List<String>> muscleGroupFocus = {
    'UPPER': ['CHEST', 'BACK', 'SHOULDERS', 'ARMS'],
    'LOWER': ['QUADRICEPS', 'HAMSTRINGS', 'GLUTES', 'CALVES'],
    'PUSH': ['CHEST', 'SHOULDERS', 'TRICEPS'],
    'PULL': ['BACK', 'BICEPS', 'FOREARMS'],
    'LEGS': ['QUADRICEPS', 'HAMSTRINGS', 'GLUTES', 'CALVES'],
    'FULL_BODY': ['CHEST', 'BACK', 'QUADRICEPS', 'HAMSTRINGS', 'GLUTES', 'SHOULDERS', 'ARMS', 'CORE'],
    'MOBILITY': ['CORE', 'HIP_FLEXORS'],
    'PELVIC_CORE': ['PELVIC_FLOOR', 'CORE', 'GLUTES'],
  };

  static const Map<String, List<String>> painContraindications = {
    'NECK': ['ex_back_005'],
    'SHOULDER': ['ex_shoulder_004', 'ex_chest_003', 'ex_shoulder_006'],
    'ELBOW': ['ex_arms_002', 'ex_arms_003'],
    'WRIST': ['ex_arms_004'],
    'LOWER_BACK': ['ex_back_005', 'ex_legs_003', 'ex_legs_004'],
    'HIP': ['ex_legs_004'],
    'KNEE': ['ex_legs_002', 'ex_legs_003', 'ex_legs_004'],
    'ANKLE': ['ex_legs_004'],
  };

  static const List<String> homeEquipment = [
    'bodyweight', 'dumbbell', 'resistanceBand',
  ];
  static const List<String> gymEquipment = [
    'bodyweight', 'dumbbell', 'barbell', 'machine', 'kettlebell',
    'resistanceBand',
  ];

  static const int minAdaptationsForDeload = 4;
  static const double deloadHardRatio = 0.4;
  static const double deloadCompletionThreshold = 0.7;
  static const double deloadPersistentRatio = 0.3;
  static const double deloadSetMultiplier = 0.7;
}
