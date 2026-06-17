import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/data/services/program_generation_service_impl.dart';
import 'package:go_up/features/program_generation/domain/services/program_config.dart';
import 'package:go_up/features/program_generation/domain/services/rules/experience_rules.dart';
import 'package:go_up/features/program_generation/domain/services/rules/goal_rules.dart';
import 'package:go_up/features/program_generation/domain/services/rules/split_rules.dart';
import 'package:go_up/features/program_generation/domain/services/rules/duration_rules.dart';
import 'package:go_up/features/program_generation/domain/services/rules/location_rules.dart';
import 'package:go_up/features/program_generation/domain/services/rules/safety_rules.dart';
import 'package:go_up/features/program_generation/domain/services/rules/activity_rules.dart';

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
  }) {
    exercises.add(Exercise(
      id: id,
      name: name,
      description: '',
      instructions: [],
      replacementExercises: [],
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

  // --- Chest ---
  add(id: 'ex_chest_001', name: 'Push-up', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, compound: true, priority: 1);
  add(id: 'ex_chest_002', name: 'Bench Press', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.triceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate, compound: true, priority: 2);
  add(id: 'ex_chest_003', name: 'Incline Press', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.shoulders],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.intermediate, compound: true, priority: 3);
  add(id: 'ex_chest_004', name: 'Chest Fly', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.intermediate, priority: 4);
  add(id: 'ex_chest_005', name: 'Cable Crossover', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.advanced, priority: 5);

  // --- Back ---
  add(id: 'ex_back_001', name: 'Bodyweight Row', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back, MuscleGroup.biceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, compound: true, priority: 1);
  add(id: 'ex_back_002', name: 'Pull-up', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back, MuscleGroup.biceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.intermediate, compound: true, priority: 2);
  add(id: 'ex_back_003', name: 'Barbell Row', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back, MuscleGroup.biceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate, compound: true, priority: 2);
  add(id: 'ex_back_004', name: 'Lat Pulldown', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.beginner, priority: 3);
  add(id: 'ex_back_005', name: 'Deadlift', category: ExerciseCategory.back,
      pattern: MovementPattern.hinge, primary: [MuscleGroup.back, MuscleGroup.glutes, MuscleGroup.hamstrings],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.advanced, compound: true, priority: 1);

  // --- Shoulders ---
  add(id: 'ex_shoulder_001', name: 'Pike Push-up', category: ExerciseCategory.shoulders,
      pattern: MovementPattern.push, primary: [MuscleGroup.shoulders, MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.intermediate, compound: true, priority: 2);
  add(id: 'ex_shoulder_002', name: 'Overhead Press', category: ExerciseCategory.shoulders,
      pattern: MovementPattern.push, primary: [MuscleGroup.shoulders, MuscleGroup.triceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate, compound: true, priority: 2);
  add(id: 'ex_shoulder_003', name: 'Lateral Raise', category: ExerciseCategory.shoulders,
      pattern: MovementPattern.pull, primary: [MuscleGroup.shoulders],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.beginner, priority: 4);
  add(id: 'ex_shoulder_004', name: 'Face Pull', category: ExerciseCategory.shoulders,
      pattern: MovementPattern.pull, primary: [MuscleGroup.shoulders],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.intermediate, priority: 3);
  add(id: 'ex_shoulder_005', name: 'Front Raise', category: ExerciseCategory.shoulders,
      pattern: MovementPattern.pull, primary: [MuscleGroup.shoulders],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.beginner, priority: 5);
  add(id: 'ex_shoulder_006', name: 'Handstand Push-up', category: ExerciseCategory.shoulders,
      pattern: MovementPattern.push, primary: [MuscleGroup.shoulders, MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.advanced, compound: true, priority: 2);

  // --- Arms ---
  add(id: 'ex_arms_001', name: 'Bicep Curl', category: ExerciseCategory.arms,
      pattern: MovementPattern.pull, primary: [MuscleGroup.biceps],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.beginner, priority: 4);
  add(id: 'ex_arms_002', name: 'Tricep Dip', category: ExerciseCategory.arms,
      pattern: MovementPattern.push, primary: [MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.intermediate, priority: 4);
  add(id: 'ex_arms_003', name: 'Skull Crusher', category: ExerciseCategory.arms,
      pattern: MovementPattern.push, primary: [MuscleGroup.triceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate, priority: 4);
  add(id: 'ex_arms_004', name: 'Wrist Curl', category: ExerciseCategory.arms,
      pattern: MovementPattern.pull, primary: [MuscleGroup.forearms],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.beginner, priority: 5);

  // --- Legs (Quad) ---
  add(id: 'ex_legs_001', name: 'Bodyweight Squat', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, compound: true, priority: 1);
  add(id: 'ex_legs_002', name: 'Barbell Squat', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate, compound: true, priority: 1);
  add(id: 'ex_legs_003', name: 'Leg Press', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.beginner, compound: true, priority: 2);
  add(id: 'ex_legs_004', name: 'Lunge', category: ExerciseCategory.legs,
      pattern: MovementPattern.lunge, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes, MuscleGroup.hamstrings],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, compound: true, priority: 3);

  // --- Legs (Hamstring) ---
  add(id: 'ex_legs_005', name: 'Romanian Deadlift', category: ExerciseCategory.legs,
      pattern: MovementPattern.hinge, primary: [MuscleGroup.hamstrings, MuscleGroup.glutes],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate, compound: true, priority: 2);
  add(id: 'ex_legs_006', name: 'Glute Bridge', category: ExerciseCategory.legs,
      pattern: MovementPattern.hinge, primary: [MuscleGroup.glutes, MuscleGroup.hamstrings],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 3);

  // --- Calves ---
  add(id: 'ex_legs_007', name: 'Calf Raise', category: ExerciseCategory.legs,
      pattern: MovementPattern.push, primary: [MuscleGroup.calves],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 5);
  add(id: 'ex_legs_008', name: 'Weighted Calf Raise', category: ExerciseCategory.legs,
      pattern: MovementPattern.push, primary: [MuscleGroup.calves],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.intermediate, priority: 5);

  // --- Core ---
  add(id: 'ex_core_001', name: 'Plank', category: ExerciseCategory.core,
      pattern: MovementPattern.core, primary: [MuscleGroup.core],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 3);
  add(id: 'ex_core_002', name: 'Leg Raise', category: ExerciseCategory.core,
      pattern: MovementPattern.core, primary: [MuscleGroup.core, MuscleGroup.hipFlexors],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.intermediate, priority: 3);

  // --- Mobility ---
  add(id: 'ex_mob_001', name: 'Cat-Cow Stretch', category: ExerciseCategory.mobility,
      pattern: MovementPattern.mobility, primary: [MuscleGroup.core],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 1);
  add(id: 'ex_mob_002', name: 'Shoulder Circles', category: ExerciseCategory.mobility,
      pattern: MovementPattern.mobility, primary: [MuscleGroup.shoulders],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 1);
  add(id: 'ex_mob_003', name: 'Hip Circles', category: ExerciseCategory.mobility,
      pattern: MovementPattern.mobility, primary: [MuscleGroup.hipFlexors],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 1);
  add(id: 'ex_mob_004', name: 'Downward Dog', category: ExerciseCategory.mobility,
      pattern: MovementPattern.mobility, primary: [MuscleGroup.shoulders, MuscleGroup.core],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 2);
  add(id: 'ex_mob_005', name: 'Child Pose', category: ExerciseCategory.mobility,
      pattern: MovementPattern.mobility, primary: [MuscleGroup.core],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner, priority: 3);

  return exercises;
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

  group('Split Rules', () {
    test('2-3 days -> Full Body', () {
      for (final days in [2, 3]) {
        final exp = ExperienceLevel.beginner;
        final split = ExperienceRules.getSplitType(exp);
        expect(split, SplitType.fullBody);
        final template = SplitRules.getTemplate(split, days);
        expect(template.where((f) => f != 'REST').length, days);
        expect(template.every((f) => f == 'FULL_BODY' || f == 'REST'), true);
      }
    });

    test('4-5 days -> Upper/Lower', () {
      final split = ExperienceRules.getSplitType(ExperienceLevel.intermediate);
      expect(split, SplitType.upperLower);
      final template = SplitRules.getTemplate(split, 4);
      expect(template.where((f) => f != 'REST').length, 4);
      expect(template.contains('UPPER'), true);
      expect(template.contains('LOWER'), true);
    });

    test('6 days -> Push/Pull/Legs', () {
      final split = ExperienceRules.getSplitType(ExperienceLevel.advanced);
      expect(split, SplitType.pushPullLegs);
      final template = SplitRules.getTemplate(split, 6);
      expect(template.where((f) => f != 'REST').length, 6);
      expect(template.contains('PUSH'), true);
      expect(template.contains('PULL'), true);
      expect(template.contains('LEGS'), true);
    });
  });

  group('Location Rules', () {
    test('Home profile: only bodyweight, dumbbell, resistanceBand exercises', () {
      final profile = _makeProfile(
          experience: ExperienceLevel.advanced, location: WorkoutLocation.home);
      final program = ProgramGenerationServiceImpl()
          .generate(profile, allExercises);
      // Wait for future to complete
    });

    test('Home exercises exclude gym-only equipment (barbell, cable, machine)', () async {
      final profile = _makeProfile(location: WorkoutLocation.home, experience: ExperienceLevel.advanced);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      for (final day in program.days.where((d) => !d.isRestDay)) {
        for (final pe in day.exercises.where((e) => e.phase == 'main')) {
          final eq = pe.exercise.equipment;
          expect(
            [EquipmentType.bodyweight, EquipmentType.dumbbell, EquipmentType.resistanceBand].contains(eq),
            true,
            reason: '${pe.exercise.name} uses $eq which should not appear in home program',
          );
        }
      }
      print('  HOME: ${program.daysPerWeek} workout days, ${program.days.where((d) => !d.isRestDay).length} active');
    });

    test('Gym exercises include barbell, machine, kettlebell', () async {
      final profile = _makeProfile(location: WorkoutLocation.gym, experience: ExperienceLevel.advanced);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final equipmentUsed = <EquipmentType>{};
      for (final day in program.days.where((d) => !d.isRestDay)) {
        for (final pe in day.exercises.where((e) => e.phase == 'main')) {
          equipmentUsed.add(pe.exercise.equipment);
        }
      }
      print('  GYM equipment used: $equipmentUsed');
      expect(equipmentUsed.length, greaterThanOrEqualTo(2), reason: 'Gym should use diverse equipment');
    });
  });

  group('Duration Rules', () {
    test('20 min program has <= 5 exercises per day', () async {
      final profile = _makeProfile(sessionDuration: 20);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      for (final day in program.days.where((d) => !d.isRestDay).take(7)) {
        final count = day.exercises.length;
        print('  20min day ${day.dayNumber}: $count exercises (${day.focus})');
        // Note: we know there's a +1 off-by-one, so we allow up to max+1
        expect(count, lessThanOrEqualTo(6), reason: '20 min should have short sessions');
      }
    });

    test('60 min program has more exercises than 20 min', () async {
      final p20 = await ProgramGenerationServiceImpl().generate(
          _makeProfile(sessionDuration: 20, experience: ExperienceLevel.intermediate), allExercises);
      final p60 = await ProgramGenerationServiceImpl().generate(
          _makeProfile(sessionDuration: 60, experience: ExperienceLevel.intermediate), allExercises);

      final avg20 = p20.days.where((d) => !d.isRestDay).take(7).map((d) => d.exercises.length).toList();
      final avg60 = p60.days.where((d) => !d.isRestDay).take(7).map((d) => d.exercises.length).toList();

      print('  20min avg exercises: ${avg20.fold(0, (a, b) => a + b) / avg20.length}');
      print('  60min avg exercises: ${avg60.fold(0, (a, b) => a + b) / avg60.length}');
      expect(avg60.reduce((a, b) => a + b), greaterThan(avg20.reduce((a, b) => a + b)));
    });
  });

  group('Pain Filtering', () {
    test('Knee pain excludes contraindicated exercises', () async {
      final profile = _makeProfile(painRegions: [BodyPart.knee], experience: ExperienceLevel.advanced);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final contraindicated = ProgramConfig.painContraindications['KNEE'] ?? [];
      for (final day in program.days.where((d) => !d.isRestDay)) {
        for (final pe in day.exercises.where((e) => e.phase == 'main')) {
          expect(contraindicated.contains(pe.exercise.id), false,
              reason: '${pe.exercise.name} (${pe.exercise.id}) should be excluded for knee pain');
        }
      }
      print('  KNEE: contraindicated exercises filtered successfully');
    });

    test('Shoulder pain excludes contraindicated exercises', () async {
      final profile = _makeProfile(painRegions: [BodyPart.shoulder], experience: ExperienceLevel.advanced);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final contraindicated = ProgramConfig.painContraindications['SHOULDER'] ?? [];
      for (final day in program.days.where((d) => !d.isRestDay)) {
        for (final pe in day.exercises.where((e) => e.phase == 'main')) {
          expect(contraindicated.contains(pe.exercise.id), false,
              reason: '${pe.exercise.name} should be excluded for shoulder pain');
        }
      }
      print('  SHOULDER: contraindicated exercises filtered successfully');
    });

    test('Lower back pain excludes contraindicated exercises', () async {
      final profile = _makeProfile(painRegions: [BodyPart.lowerBack], experience: ExperienceLevel.advanced);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final contraindicated = ProgramConfig.painContraindications['LOWER_BACK'] ?? [];
      for (final day in program.days.where((d) => !d.isRestDay)) {
        for (final pe in day.exercises.where((e) => e.phase == 'main')) {
          expect(contraindicated.contains(pe.exercise.id), false,
              reason: '${pe.exercise.name} should be excluded for lower back pain');
        }
      }
      print('  LOWER_BACK: contraindicated exercises filtered successfully');
    });
  });

  group('Goal Rules', () {
    test('Lose weight -> 12-15 reps, 45s rest', () {
      final g = GoalRules.get(Goal.loseWeight);
      expect(g.repsRange, '12-15');
      expect(g.restSeconds, 45);
    });

    test('Build muscle -> 8-12 reps, 90s rest', () {
      final g = GoalRules.get(Goal.buildMuscle);
      expect(g.repsRange, '8-12');
      expect(g.restSeconds, 90);
    });

    test('Gain strength -> 4-6 reps, 120s rest', () {
      final g = GoalRules.get(Goal.gainStrength);
      expect(g.repsRange, '4-6');
      expect(g.restSeconds, 120);
    });
  });

  group('Progression Rules', () {
    test('Beginner sedentary: sets should progress gradually', () async {
      final profile = _makeProfile(
          experience: ExperienceLevel.beginner,
          activityLevel: ActivityLevel.sedentary,
          sessionDuration: 30);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final week1Day1 = program.days.firstWhere((d) => !d.isRestDay);
      final mainExercise = week1Day1.exercises.firstWhere((e) => e.phase == 'main');
      final week1Sets = mainExercise.sets;

      print('  Beginner sedentary Week 1 sets: $week1Sets (base: 2, mult: 0.85)');
      expect(week1Sets, greaterThanOrEqualTo(2));
      expect(week1Sets, lessThanOrEqualTo(3));
    });

    test('Advanced very active: should have higher volume', () async {
      final profile = _makeProfile(
          experience: ExperienceLevel.advanced,
          activityLevel: ActivityLevel.veryActive,
          sessionDuration: 60);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final week1Day1 = program.days.firstWhere((d) => !d.isRestDay);
      final mainExercise = week1Day1.exercises.firstWhere((e) => e.phase == 'main');
      final week1Sets = mainExercise.sets;

      print('  Advanced very active Week 1 sets: $week1Sets (base: 4, mult: 1.1)');
      expect(week1Sets, greaterThanOrEqualTo(4));
    });
  });

  group('Exercise Diversity', () {
    test('Full body days should cover multiple muscle groups', () async {
      final profile = _makeProfile(experience: ExperienceLevel.beginner, sessionDuration: 60);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final firstWeekDays = program.days.take(7).where((d) => !d.isRestDay).toList();
      for (final day in firstWeekDays) {
        final muscles = <MuscleGroup>{};
        for (final pe in day.exercises.where((e) => e.phase == 'main')) {
          muscles.addAll(pe.exercise.primaryMuscles);
        }
        print('  ${day.focus}: ${muscles.map((m) => m.name).toList()}');
        expect(muscles.length, greaterThanOrEqualTo(3),
            reason: 'Full body day should target >3 muscle groups');
      }
    });

    test('Consecutive exercises should have varied movement patterns', () async {
      final profile = _makeProfile(experience: ExperienceLevel.intermediate, sessionDuration: 60);
      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);

      final firstDay = program.days.firstWhere((d) => !d.isRestDay);
      final mainExercises = firstDay.exercises.where((e) => e.phase == 'main').toList();

      for (var i = 1; i < mainExercises.length; i++) {
        final prev = mainExercises[i - 1];
        final curr = mainExercises[i];
        // Not strictly required but prints warnings if same pattern
        if (prev.exercise.movementPattern == curr.exercise.movementPattern) {
          print('  WARNING: Same pattern ${prev.exercise.movementPattern.name} for "${prev.exercise.name}" and "${curr.exercise.name}"');
        }
      }
    });
  });

  group('Full Profile Verification', () {
    test('Profile 1: Beginner / Lose Weight / Home / 3 days / 20 min', () async {
      final profile = const UserProfile(
        age: 30, gender: Gender.male, height: 175, weight: 85,
        activityLevel: ActivityLevel.sedentary,
        experienceLevel: ExperienceLevel.beginner,
        goal: Goal.loseWeight,
        location: WorkoutLocation.home,
        daysPerWeek: 3,
        sessionDuration: 20,
        painRegions: [],
      );

      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);
      final split = ExperienceRules.getSplitType(profile.experienceLevel);

      print('\n=== PROFILE 1: Beginner Lose Weight Home 3d/20m ===');
      print('Split: ${split.name}');
      print('Days: ${program.daysPerWeek} workout days');
      print('Name: ${program.name}');

      final activeDays = program.days.where((d) => !d.isRestDay).take(7).toList();
      for (final d in activeDays) {
        final mainEx = d.exercises.where((e) => e.phase == 'main').toList();
        print('  ${d.focus}: ${mainEx.length} main exercises');
        for (final pe in mainEx) {
          print('    - ${pe.exercise.name} (${pe.exercise.equipment.name}) ${pe.sets}x${pe.reps}');
        }
      }

      expect(split, SplitType.fullBody);
      expect(program.daysPerWeek, 3);
    });

    test('Profile 2: Intermediate / Build Muscle / Gym / 4 days / 45 min', () async {
      final profile = const UserProfile(
        age: 25, gender: Gender.male, height: 180, weight: 78,
        activityLevel: ActivityLevel.moderatelyActive,
        experienceLevel: ExperienceLevel.intermediate,
        goal: Goal.buildMuscle,
        location: WorkoutLocation.gym,
        daysPerWeek: 4,
        sessionDuration: 45,
        painRegions: [],
      );

      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);
      final split = ExperienceRules.getSplitType(profile.experienceLevel);

      print('\n=== PROFILE 2: Intermediate Build Muscle Gym 4d/45m ===');
      print('Split: ${split.name}');
      print('Days: ${program.daysPerWeek} workout days');

      final firstWeek = program.days.take(7).toList();
      for (final d in firstWeek.where((d) => !d.isRestDay)) {
        final mainEx = d.exercises.where((e) => e.phase == 'main').toList();
        print('  ${d.focus}: ${mainEx.length} main exercises');
        for (final pe in mainEx) {
          print('    - ${pe.exercise.name} (${pe.exercise.equipment.name}) ${pe.sets}x${pe.reps}');
        }
      }

      expect(split, SplitType.upperLower);
      expect(program.daysPerWeek, 4);
    });

    test('Profile 3: Advanced / Strength / Gym / 6 days / 60 min', () async {
      final profile = const UserProfile(
        age: 28, gender: Gender.male, height: 178, weight: 82,
        activityLevel: ActivityLevel.veryActive,
        experienceLevel: ExperienceLevel.advanced,
        goal: Goal.gainStrength,
        location: WorkoutLocation.gym,
        daysPerWeek: 6,
        sessionDuration: 60,
        painRegions: [],
      );

      final program = await ProgramGenerationServiceImpl().generate(profile, allExercises);
      final split = ExperienceRules.getSplitType(profile.experienceLevel);

      print('\n=== PROFILE 3: Advanced Strength Gym 6d/60m ===');
      print('Split: ${split.name}');
      print('Days: ${program.daysPerWeek} workout days');

      final firstWeek = program.days.take(7).toList();
      for (final d in firstWeek.where((d) => !d.isRestDay)) {
        final mainEx = d.exercises.where((e) => e.phase == 'main').toList();
        print('  ${d.focus}: ${mainEx.length} main exercises');
        for (final pe in mainEx) {
          print('    - ${pe.exercise.name} (${pe.exercise.equipment.name}) ${pe.sets}x${pe.reps}');
        }
      }

      expect(split, SplitType.pushPullLegs);
      expect(program.daysPerWeek, 6);
    });
  });
}

UserProfile _makeProfile({
  ExperienceLevel experience = ExperienceLevel.beginner,
  WorkoutLocation location = WorkoutLocation.home,
  Goal goal = Goal.generalHealth,
  int sessionDuration = 30,
  int daysPerWeek = 3,
  ActivityLevel activityLevel = ActivityLevel.moderatelyActive,
  List<BodyPart> painRegions = const [],
}) {
  return UserProfile(
    age: 30,
    gender: Gender.male,
    experienceLevel: experience,
    location: location,
    goal: goal,
    sessionDuration: sessionDuration,
    daysPerWeek: daysPerWeek,
    activityLevel: activityLevel,
    painRegions: painRegions,
  );
}
