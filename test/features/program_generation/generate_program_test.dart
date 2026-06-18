import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/data/json_store.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/exercise_library/domain/repositories/exercise_repository.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/onboarding/domain/repositories/user_profile_repository.dart';
import 'package:go_up/features/program_generation/domain/usecases/generate_program.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GenerateProgramUseCase', () {
    late GenerateProgramUseCase useCase;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      JsonStore.clearCache();
      useCase = GenerateProgramUseCase(
        exerciseRepository: FakeExerciseRepository(),
        userProfileRepository: FakeUserProfileRepository(),
      );
    });

    test('generateProgram creates a program with days', () async {
      final program = await useCase.execute();

      expect(program, isNotNull);
      expect(program.days, isNotEmpty);
    });

    test('generateProgram creates days with exercises', () async {
      final program = await useCase.execute();

      final workoutDays = program.days.where((d) => !d.isRestDay).toList();
      expect(workoutDays, isNotEmpty);

      for (final day in workoutDays) {
        expect(day.exercises, isNotEmpty);
      }
    });

    test('rest days have no exercises', () async {
      final program = await useCase.execute();

      final restDays = program.days.where((d) => d.isRestDay).toList();
      for (final day in restDays) {
        expect(day.exercises, isEmpty);
      }
    });
  });
}

class FakeExerciseRepository implements ExerciseRepository {
  @override
  Future<List<Exercise>> getAllExercises() async {
    return [
      _createExercise(
        id: 'bench_press',
        name: 'Bench Press',
        category: ExerciseCategory.chest,
        movementPattern: MovementPattern.push,
        isCompound: true,
        priority: 1,
        primaryMuscles: [MuscleGroup.chest, MuscleGroup.shoulders, MuscleGroup.triceps],
        equipment: EquipmentType.barbell,
        difficulty: DifficultyLevel.intermediate,
        contraindications: [],
      ),
      _createExercise(
        id: 'squat',
        name: 'Squat',
        category: ExerciseCategory.legs,
        movementPattern: MovementPattern.squat,
        isCompound: true,
        priority: 1,
        primaryMuscles: [MuscleGroup.quadriceps, MuscleGroup.hamstrings, MuscleGroup.glutes],
        equipment: EquipmentType.barbell,
        difficulty: DifficultyLevel.intermediate,
        contraindications: [],
      ),
      _createExercise(
        id: 'deadlift',
        name: 'Deadlift',
        category: ExerciseCategory.back,
        movementPattern: MovementPattern.hinge,
        isCompound: true,
        priority: 1,
        primaryMuscles: [MuscleGroup.back, MuscleGroup.hamstrings, MuscleGroup.glutes],
        equipment: EquipmentType.barbell,
        difficulty: DifficultyLevel.advanced,
        contraindications: [],
      ),
      _createExercise(
        id: 'pull_up',
        name: 'Pull Up',
        category: ExerciseCategory.back,
        movementPattern: MovementPattern.pull,
        isCompound: true,
        priority: 1,
        primaryMuscles: [MuscleGroup.back, MuscleGroup.biceps],
        equipment: EquipmentType.bodyweight,
        difficulty: DifficultyLevel.intermediate,
        contraindications: [],
      ),
      _createExercise(
        id: 'overhead_press',
        name: 'Overhead Press',
        category: ExerciseCategory.shoulders,
        movementPattern: MovementPattern.push,
        isCompound: true,
        priority: 2,
        primaryMuscles: [MuscleGroup.shoulders, MuscleGroup.triceps],
        equipment: EquipmentType.barbell,
        difficulty: DifficultyLevel.intermediate,
        contraindications: [],
      ),
      _createExercise(
        id: 'bicep_curl',
        name: 'Bicep Curl',
        category: ExerciseCategory.arms,
        movementPattern: MovementPattern.pull,
        isCompound: false,
        priority: 3,
        primaryMuscles: [MuscleGroup.biceps],
        equipment: EquipmentType.dumbbell,
        difficulty: DifficultyLevel.beginner,
        contraindications: [],
      ),
      _createExercise(
        id: 'leg_raise',
        name: 'Leg Raise',
        category: ExerciseCategory.core,
        movementPattern: MovementPattern.core,
        isCompound: false,
        priority: 3,
        primaryMuscles: [MuscleGroup.core],
        equipment: EquipmentType.bodyweight,
        difficulty: DifficultyLevel.beginner,
        contraindications: [],
      ),
      _createExercise(
        id: 'lunge',
        name: 'Lunge',
        category: ExerciseCategory.legs,
        movementPattern: MovementPattern.lunge,
        isCompound: true,
        priority: 2,
        primaryMuscles: [MuscleGroup.quadriceps, MuscleGroup.glutes],
        equipment: EquipmentType.bodyweight,
        difficulty: DifficultyLevel.beginner,
        contraindications: [],
      ),
      _createExercise(
        id: 'plank',
        name: 'Plank',
        category: ExerciseCategory.core,
        movementPattern: MovementPattern.core,
        isCompound: false,
        priority: 2,
        primaryMuscles: [MuscleGroup.core],
        equipment: EquipmentType.bodyweight,
        difficulty: DifficultyLevel.beginner,
        contraindications: [],
      ),
      _createExercise(
        id: 'face_pull',
        name: 'Face Pull',
        category: ExerciseCategory.shoulders,
        movementPattern: MovementPattern.pull,
        isCompound: false,
        priority: 3,
        primaryMuscles: [MuscleGroup.shoulders, MuscleGroup.back],
        equipment: EquipmentType.resistanceBand,
        difficulty: DifficultyLevel.beginner,
        contraindications: [],
      ),
    ];
  }

  @override
  Future<Exercise?> getExerciseById(String id) async {
    final exercises = await getAllExercises();
    return exercises.firstWhere((e) => e.id == id);
  }

  @override
  Future<List<Exercise>> getExercisesByCategory(ExerciseCategory category) async {
    final exercises = await getAllExercises();
    return exercises.where((e) => e.category == category).toList();
  }

  @override
  Future<void> seedExercisesIfNeeded() async {}

  Exercise _createExercise({
    required String id,
    required String name,
    required ExerciseCategory category,
    required MovementPattern movementPattern,
    required bool isCompound,
    required int priority,
    required List<MuscleGroup> primaryMuscles,
    required EquipmentType equipment,
    required DifficultyLevel difficulty,
    required List<BodyPart> contraindications,
  }) {
    return Exercise(
      id: id,
      name: name,
      description: 'Description for $name',
      instructions: ['Step 1', 'Step 2'],
      category: category,
      movementPattern: movementPattern,
      isCompound: isCompound,
      priority: priority,
      primaryMuscles: primaryMuscles,
      secondaryMuscles: [],
      equipment: equipment,
      difficulty: difficulty,
      contraindications: contraindications,
      replacementExercises: [],
      images: const ExerciseImages(
        startPositionUrl: '',
        midPositionUrl: '',
        endPositionUrl: '',
      ),
    );
  }
}

class FakeUserProfileRepository implements UserProfileRepository {
  @override
  Future<UserProfile?> getUserProfile() async {
    return const UserProfile(
      age: 30,
      gender: Gender.male,
      activityLevel: ActivityLevel.moderatelyActive,
      experienceLevel: ExperienceLevel.beginner,
      goal: Goal.buildMuscle,
      location: WorkoutLocation.gym,
      daysPerWeek: 3,
      sessionDuration: 45,
      painRegions: [],
    );
  }

  @override
  Future<bool> hasCompletedOnboarding() async => true;

  @override
  Future<void> saveUserProfile(UserProfile profile) async {}

  @override
  Future<void> setOnboardingCompleted(bool completed) async {}
}
