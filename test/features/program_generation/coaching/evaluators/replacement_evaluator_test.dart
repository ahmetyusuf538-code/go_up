import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';

Exercise _exercise({
  required String id,
  required String name,
  required ExerciseCategory category,
  required MovementPattern movementPattern,
  required bool isCompound,
  required int priority,
  required List<MuscleGroup> primaryMuscles,
  required EquipmentType equipment,
  List<String> replacementExercises = const [],
}) {
  return Exercise(
    id: id,
    name: name,
    description: '$name description',
    instructions: ['step 1'],
    category: category,
    movementPattern: movementPattern,
    isCompound: isCompound,
    priority: priority,
    primaryMuscles: primaryMuscles,
    secondaryMuscles: [],
    equipment: equipment,
    difficulty: DifficultyLevel.intermediate,
    contraindications: [],
    replacementExercises: replacementExercises,
    images: const ExerciseImages(
      startPositionUrl: '',
      midPositionUrl: '',
      endPositionUrl: '',
    ),
  );
}

class _FakeExerciseCatalog implements ExerciseCatalog {
  final List<Exercise> _exercises;
  _FakeExerciseCatalog(this._exercises);

  @override
  List<Exercise> get availableExercises => _exercises;

  @override
  Exercise? getById(String id) {
    try {
      return _exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}

UserProfile _defaultProfile() => UserProfile(
      age: 30,
      gender: Gender.male,
      experienceLevel: ExperienceLevel.beginner,
      location: WorkoutLocation.gym,
      goal: Goal.buildMuscle,
      sessionDuration: 45,
      daysPerWeek: 3,
      activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );

void main() {
  test('hard exercise with replacement available triggers replacement', () {
    final replacement = _exercise(
      id: 'ex_legs_010',
      name: 'Hack Squat',
      category: ExerciseCategory.legs,
      movementPattern: MovementPattern.squat,
      isCompound: true,
      priority: 3,
      primaryMuscles: [MuscleGroup.quadriceps],
      equipment: EquipmentType.dumbbell,
    );

    final hardExercise = _exercise(
      id: 'ex_legs_001',
      name: 'Barbell Squat',
      category: ExerciseCategory.legs,
      movementPattern: MovementPattern.squat,
      isCompound: true,
      priority: 2,
      primaryMuscles: [MuscleGroup.quadriceps],
      equipment: EquipmentType.dumbbell,
      replacementExercises: [replacement.id],
    );

    final catalog = _FakeExerciseCatalog([hardExercise, replacement]);

    final evaluator = ReplacementSignalEvaluator(
      exerciseCatalog: catalog,
    );

    final context = CoachingContext(
      profile: _defaultProfile(),
      memory: const ProgramMemory(),
      adaptations: {
        hardExercise.id: const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 3,
        ),
      },
      recentExerciseIds: {},
    );

    final result = evaluator.evaluate(context);
    expect(result, hasLength(1));
    expect(result.first.id, 'replace_ex_legs_001');
    expect(result.first.type, RecommendationType.replacement);
    expect(result.first.exerciseId, 'ex_legs_001');
    expect(result.first.replacementId, 'ex_legs_010');
    expect(result.first.priority, 2);
  });

  test('preferences pending returns empty', () {
    final replacement = _exercise(
      id: 'ex_legs_010',
      name: 'Hack Squat',
      category: ExerciseCategory.legs,
      movementPattern: MovementPattern.squat,
      isCompound: true,
      priority: 3,
      primaryMuscles: [MuscleGroup.quadriceps],
      equipment: EquipmentType.dumbbell,
    );

    final hardExercise = _exercise(
      id: 'ex_legs_001',
      name: 'Barbell Squat',
      category: ExerciseCategory.legs,
      movementPattern: MovementPattern.squat,
      isCompound: true,
      priority: 2,
      primaryMuscles: [MuscleGroup.quadriceps],
      equipment: EquipmentType.dumbbell,
      replacementExercises: [replacement.id],
    );

    final catalog = _FakeExerciseCatalog([hardExercise, replacement]);

    final evaluator = ReplacementSignalEvaluator(
      exerciseCatalog: catalog,
    );

    final context = CoachingContext(
      profile: _defaultProfile(),
      memory: const ProgramMemory(
        replacementPreferences: {'ex_back_001': 'ex_back_010'},
      ),
      adaptations: {
        hardExercise.id: const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 3,
        ),
      },
      recentExerciseIds: {},
    );

    final result = evaluator.evaluate(context);
    expect(result, isEmpty);
  });
}
