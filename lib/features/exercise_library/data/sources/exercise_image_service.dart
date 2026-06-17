/// Maps exercise IDs to image URLs.
/// Replace these placeholder URLs with real CDN-hosted exercise images.
class ExerciseImageService {
  static const _base = 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises';

  /// Returns 2 static images (start position, end position) for an exercise.
  static List<String> images(String exerciseId) {
    final name = _exerciseName(exerciseId);
    if (name == null) return [];
    return [
      '$_base/${name}_0.gif',
      '$_base/${name}_1.gif',
    ];
  }

  /// Returns a Lottie animation URL for an exercise (3D view).
  static String? animation(String exerciseId) {
    final name = _animationName(exerciseId);
    if (name == null) return null;
    return 'https://assets2.lottiefiles.com/packages/lf20_$name.json';
  }

  /// Maps our exercise IDs to free-exercise-db image names.
  static String? _exerciseName(String id) {
    final name = _imageMap[id];
    if (name != null) return name;

    // Fallback: generate URL from exercise ID pattern
    if (id.startsWith('ex_')) {
      final parts = id.substring(3).split('_');
      if (parts.length >= 2) {
        return '${parts[1]}_${parts[0]}';
      }
    }
    return null;
  }

  /// Maps exercises to Lottie animation IDs.
  static String? _animationName(String id) {
    return _lottieMap[id];
  }

  static const _imageMap = {
    'ex_legs_001': 'bodyweight_squat',
    'ex_legs_002': 'lunge',
    'ex_legs_003': 'leg_press',
    'ex_legs_004': 'romanian_deadlift',
    'ex_legs_005': 'calf_raise',
    'ex_legs_006': 'glute_bridge',
    'ex_legs_007': 'step_up',
    'ex_legs_008': 'bulgarian_split_squat',
    'ex_legs_009': 'sumo_squat',
    'ex_legs_010': 'wall_sit',
    'ex_chest_001': 'push_up',
    'ex_chest_002': 'dumbbell_bench_press',
    'ex_chest_003': 'barbell_bench_press',
    'ex_chest_004': 'incline_dumbbell_press',
    'ex_chest_005': 'chest_dip',
    'ex_chest_006': 'cable_fly',
    'ex_chest_007': 'dumbbell_fly',
    'ex_chest_008': 'decline_push_up',
    'ex_chest_009': 'machine_chest_press',
    'ex_chest_010': 'resistance_band_press',
    'ex_back_001': 'pull_up',
    'ex_back_002': 'barbell_row',
    'ex_back_003': 'dumbbell_row',
    'ex_back_004': 'lat_pulldown',
    'ex_back_005': 'deadlift',
    'ex_back_006': 'seated_cable_row',
    'ex_back_007': 'face_pull',
    'ex_back_008': 'inverted_row',
    'ex_back_009': 'reverse_fly',
    'ex_back_010': 'resistance_band_pull_apart',
    'ex_shoulder_001': 'overhead_press',
    'ex_shoulder_002': 'lateral_raise',
    'ex_shoulder_003': 'front_raise',
    'ex_shoulder_004': 'arnold_press',
    'ex_shoulder_005': 'upright_row',
    'ex_shoulder_006': 'rear_delt_fly',
    'ex_shoulder_007': 'bent_over_lateral_raise',
    'ex_shoulder_008': 'dumbbell_shrug',
    'ex_shoulder_009': 'pike_push_up',
    'ex_shoulder_010': 'resistance_band_shoulder_press',
    'ex_arms_001': 'bicep_curl',
    'ex_arms_002': 'hammer_curl',
    'ex_arms_003': 'concentration_curl',
    'ex_arms_004': 'tricep_dip',
    'ex_arms_005': 'skull_crusher',
    'ex_arms_006': 'tricep_pushdown',
    'ex_arms_007': 'resistance_band_tricep_pushdown',
    'ex_arms_008': 'wrist_curl',
    'ex_arms_009': 'reverse_curl',
    'ex_arms_010': 'preacher_curl',
    'ex_core_001': 'plank',
    'ex_core_002': 'crunch',
    'ex_core_003': 'russian_twist',
    'ex_core_004': 'bicycle_crunch',
    'ex_core_005': 'mountain_climber',
    'ex_core_006': 'dead_bug',
    'ex_core_007': 'hollow_hold',
    'ex_core_008': 'leg_raise',
    'ex_core_009': 'flutter_kick',
    'ex_core_010': 'side_plank',
    'ex_fullbody_001': 'burpee',
    'ex_fullbody_002': 'thruster',
    'ex_fullbody_003': 'devil_press',
    'ex_fullbody_004': 'kettlebell_swing',
    'ex_fullbody_005': 'battle_rope',
    'ex_fullbody_006': 'box_jump',
    'ex_fullbody_007': 'clean_and_press',
    'ex_fullbody_008': 'snatch',
    'ex_fullbody_009': 'farmer_walk',
    'ex_fullbody_010': 'sled_push',
  };

  static const _lottieMap = {
    'ex_legs_001': 'squat',
    'ex_legs_002': 'lunge',
    'ex_legs_003': 'leg_press',
    'ex_legs_004': 'romanian_deadlift',
    'ex_legs_005': 'calf_raise',
    'ex_legs_006': 'glute_bridge',
    'ex_legs_007': 'step_up',
    'ex_chest_001': 'push_up',
    'ex_chest_002': 'bench_press',
    'ex_chest_003': 'bench_press',
    'ex_back_001': 'pull_up',
    'ex_back_002': 'barbell_row',
    'ex_back_003': 'dumbbell_row',
    'ex_back_005': 'deadlift',
    'ex_shoulder_001': 'overhead_press',
    'ex_shoulder_002': 'lateral_raise',
    'ex_arms_001': 'bicep_curl',
    'ex_arms_002': 'hammer_curl',
    'ex_arms_004': 'tricep_dip',
    'ex_core_001': 'plank',
    'ex_core_002': 'crunch',
    'ex_core_003': 'russian_twist',
    'ex_core_004': 'bicycle_crunch',
    'ex_core_005': 'mountain_climber',
    'ex_fullbody_001': 'burpee',
    'ex_fullbody_002': 'thruster',
    'ex_fullbody_006': 'box_jump',
  };
}
