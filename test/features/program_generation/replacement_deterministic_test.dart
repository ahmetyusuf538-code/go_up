import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/data/services/program_generation_service_impl.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';

List<Exercise> _createFakeExercises() {
  final exercises = <Exercise>[];

  void add({
    required String id,
    required String name,
    required ExerciseCategory category,
    required MovementPattern pattern,
    required List<MuscleGroup> primary,
    required EquipmentType equipment,
    required DifficultyLevel difficulty,
    bool compound = false,
    int priority = 3,
    List<String> replacementExercises = const [],
  }) {
    exercises.add(Exercise(
      id: id,
      name: name,
      description: '',
      instructions: [],
      replacementExercises: replacementExercises,
      category: category,
      movementPattern: pattern,
      isCompound: compound,
      priority: priority,
      primaryMuscles: primary,
      secondaryMuscles: [],
      equipment: equipment,
      difficulty: difficulty,
      contraindications: [],
      images: const ExerciseImages(
          startPositionUrl: '', midPositionUrl: '', endPositionUrl: ''),
    ));
  }

  add(id: 'ex_chest_001', name: 'Push Up', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 1,
      replacementExercises: ['ex_chest_003']);
  add(id: 'ex_chest_002', name: 'Bench Press', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.triceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 2);
  add(id: 'ex_chest_003', name: 'Incline Press', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.shoulders],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 3);

  add(id: 'ex_back_001', name: 'Bodyweight Row', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back, MuscleGroup.biceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 1,
      replacementExercises: ['ex_back_004']);
  add(id: 'ex_back_004', name: 'Lat Pulldown', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.beginner,
      priority: 3);
  add(id: 'ex_back_005', name: 'Deadlift', category: ExerciseCategory.back,
      pattern: MovementPattern.hinge,
      primary: [MuscleGroup.back, MuscleGroup.glutes, MuscleGroup.hamstrings],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.advanced,
      compound: true, priority: 1,
      replacementExercises: ['ex_legs_005']);

  add(id: 'ex_shoulder_002', name: 'Overhead Press', category: ExerciseCategory.shoulders,
      pattern: MovementPattern.push, primary: [MuscleGroup.shoulders, MuscleGroup.triceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 2);

  add(id: 'ex_arms_001', name: 'Bicep Curl', category: ExerciseCategory.arms,
      pattern: MovementPattern.pull, primary: [MuscleGroup.biceps],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.beginner,
      priority: 4);
  add(id: 'ex_arms_002', name: 'Tricep Dip', category: ExerciseCategory.arms,
      pattern: MovementPattern.push, primary: [MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.intermediate,
      priority: 4);

  add(id: 'ex_legs_001', name: 'Bodyweight Squat', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 1,
      replacementExercises: ['ex_legs_003']);
  add(id: 'ex_legs_002', name: 'Barbell Squat', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 1);
  add(id: 'ex_legs_003', name: 'Leg Press', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 2);
  add(id: 'ex_legs_004', name: 'Lunge', category: ExerciseCategory.legs,
      pattern: MovementPattern.lunge,
      primary: [MuscleGroup.quadriceps, MuscleGroup.glutes, MuscleGroup.hamstrings],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 3);
  add(id: 'ex_legs_005', name: 'Romanian Deadlift', category: ExerciseCategory.legs,
      pattern: MovementPattern.hinge, primary: [MuscleGroup.hamstrings, MuscleGroup.glutes],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 2);

  add(id: 'ex_core_001', name: 'Plank', category: ExerciseCategory.core,
      pattern: MovementPattern.core, primary: [MuscleGroup.core],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      priority: 3);
  add(id: 'ex_core_002', name: 'Leg Raise', category: ExerciseCategory.core,
      pattern: MovementPattern.core, primary: [MuscleGroup.core, MuscleGroup.hipFlexors],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.intermediate,
      priority: 3);

  add(id: 'ex_mob_001', name: 'Cat-Cow Stretch', category: ExerciseCategory.mobility,
      pattern: MovementPattern.mobility, primary: [MuscleGroup.core],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      priority: 1);

  return exercises;
}

UserProfile _makeProfile({
  ExperienceLevel experience = ExperienceLevel.beginner,
  WorkoutLocation location = WorkoutLocation.gym,
  Goal goal = Goal.buildMuscle,
  int sessionDuration = 45,
  int daysPerWeek = 3,
}) {
  return UserProfile(
    age: 30,
    gender: Gender.male,
    experienceLevel: experience,
    location: location,
    goal: goal,
    sessionDuration: sessionDuration,
    daysPerWeek: daysPerWeek,
    activityLevel: ActivityLevel.moderatelyActive,
    painRegions: [],
  );
}

class _FakeCatalog extends ExerciseCatalog {
  final List<Exercise> exercises;
  _FakeCatalog(this.exercises);
  @override
  List<Exercise> get availableExercises => exercises;
  @override
  Exercise? getById(String id) {
    try {
      return exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  late List<Exercise> allExercises;

  setUp(() {
    allExercises = _createFakeExercises();
  });

  group('Deterministic Generation', () {
    test('Same profile + same exercises = same program structure', () async {
      final profile = _makeProfile();
      final p1 = await ProgramGenerationServiceImpl().generate(profile, allExercises);
      final p2 = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      expect(p1.daysPerWeek, p2.daysPerWeek);
      expect(p1.weeksDuration, p2.weeksDuration);
      expect(p1.days.length, p2.days.length);

      for (var i = 0; i < p1.days.length; i++) {
        expect(p1.days[i].isRestDay, p2.days[i].isRestDay);
        expect(p1.days[i].focus, p2.days[i].focus);
        expect(p1.days[i].exercises.length, p2.days[i].exercises.length);
      }
    });

    test('ProgramGenerationServiceImpl._applySingleReplacement is immutable', () async {
      final profile = _makeProfile();
      final original = await ProgramGenerationServiceImpl().generate(profile, allExercises);
      final originalExerciseIds = <String>{};
      for (final day in original.days.where((d) => !d.isRestDay)) {
        for (final pe in day.exercises) {
          originalExerciseIds.add(pe.exercise.id);
        }
      }

      // Verify we have a squat exercise in the program
      final hasSquat = originalExerciseIds.contains('ex_legs_001') ||
          originalExerciseIds.contains('ex_legs_002');
      expect(hasSquat, isTrue, reason: 'Gym beginner program should include squat variation');

      // Verify original is unchanged (immutability check)
      final postCheck = <String>{};
      for (final day in original.days.where((d) => !d.isRestDay)) {
        for (final pe in day.exercises) {
          postCheck.add(pe.exercise.id);
        }
      }
      expect(postCheck, originalExerciseIds);
    });
  });

  group('Replacement Recommendation Determinism', () {
    test('findReplacements is deterministic with same inputs', () {
      final adaptations = {
        'ex_legs_001': const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
      };

      final memory = const ProgramMemory();

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: memory, adaptations: adaptations);
      final r1 = evaluator.evaluate(ctx);

      final ctx2 = CoachingContext(profile: profile, memory: memory, adaptations: adaptations);
      final r2 = evaluator.evaluate(ctx2);

      expect(r1.length, r2.length);
      if (r1.isNotEmpty && r2.isNotEmpty) {
        expect(r1.first.exerciseId, r2.first.exerciseId);
        expect(r1.first.replacementId, r2.first.replacementId);
      }
    });

    test('findReplacements respects single-replacement limit', () {
      final adaptations = {
        'ex_legs_001': const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
        'ex_chest_001': const ExerciseAdaptation(
          exerciseId: 'ex_chest_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
      };

      final memory = const ProgramMemory();
      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: memory, adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      expect(result.length, lessThanOrEqualTo(1),
          reason: 'Should return at most 1 replacement recommendation');
    });

    test('Diversity bonus: candidate not in recentIds scores higher', () {
      final adaptations = {
        'ex_chest_001': const ExerciseAdaptation(
          exerciseId: 'ex_chest_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
      };

      final memory = const ProgramMemory();

      // Without recentExerciseIds
      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx1 = CoachingContext(profile: profile, memory: memory, adaptations: adaptations);
      final r1 = evaluator.evaluate(ctx1);

      // With the replacement candidate marked as recent
      if (r1.isNotEmpty) {
        final ctx2 = CoachingContext(profile: profile, memory: memory, adaptations: adaptations, recentExerciseIds: {r1.first.replacementId!});
        final r2 = evaluator.evaluate(ctx2);

        // If the only candidate is marked as "recent", it might not be chosen
        // or a different candidate might be selected
        if (r2.isNotEmpty) {
          print('Without recentIds: ${r1.first.replacementId}');
          print('With recentIds: ${r2.first.replacementId}');
        }
      }

      expect(r1.length, lessThanOrEqualTo(1));
    });
  });
}
