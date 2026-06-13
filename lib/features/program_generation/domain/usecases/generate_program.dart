import '../../../../core/domain/enums.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../onboarding/domain/repositories/user_profile_repository.dart';
import '../../data/sources/program_rules_loader.dart';
import '../models/program.dart';
import '../models/program_day.dart';
import '../models/program_exercise.dart';
import '../models/program_rules.dart';

class GenerateProgramUseCase {
  final ExerciseRepository _exerciseRepository;
  final UserProfileRepository _userProfileRepository;

  GenerateProgramUseCase({
    required ExerciseRepository exerciseRepository,
    required UserProfileRepository userProfileRepository,
  })  : _exerciseRepository = exerciseRepository,
        _userProfileRepository = userProfileRepository;

  Future<Program> execute() async {
    final profile = await _userProfileRepository.getUserProfile();
    if (profile == null) throw Exception('User profile not found');

    final rules = await ProgramRulesLoader.load();
    final exercises = await _exerciseRepository.getAllExercises();

    final filtered = _filterExercises(exercises, profile, rules);
    final splitTemplate = _getSplitTemplate(profile, rules);

    return _buildProgram(profile, rules, filtered, splitTemplate);
  }

  String _toSnakeCaseUpper(String camelCase) {
    return camelCase
        .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m.group(0)}')
        .toUpperCase();
  }

  String _toCamelCase(String snakeCase) {
    final parts = snakeCase.toLowerCase().split('_');
    if (parts.length == 1) return parts[0];
    return parts[0] +
        parts.sublist(1).map((w) => w[0].toUpperCase() + w.substring(1)).join();
  }

  List<Exercise> _filterExercises(
    List<Exercise> exercises,
    UserProfile profile,
    ProgramRules rules,
  ) {
    final locationKey = _toSnakeCaseUpper(profile.location.name);
    final locationRule = rules.locationRules[locationKey];
    if (locationRule == null) {
      throw Exception('Location rule not found for: $locationKey');
    }

    final allowedEquipment = <EquipmentType>{};
    for (final e in locationRule.allowedEquipment) {
      try {
        allowedEquipment.add(EquipmentType.values.byName(_toCamelCase(e)));
      } catch (_) {
        // Skip unknown equipment types
      }
    }

    final contraindicatedExerciseIds = <String>{};
    for (final bodyPart in profile.painRegions) {
      final bodyPartKey = _toSnakeCaseUpper(bodyPart.name);
      final excludedIds =
          rules.safetyRules.painContraindications[bodyPartKey] ?? [];
      contraindicatedExerciseIds.addAll(excludedIds);
    }

    final allowedDifficulty = <DifficultyLevel>[];
    switch (profile.experienceLevel) {
      case ExperienceLevel.beginner:
        allowedDifficulty.add(DifficultyLevel.beginner);
      case ExperienceLevel.intermediate:
        allowedDifficulty.addAll([
          DifficultyLevel.beginner,
          DifficultyLevel.intermediate,
        ]);
      case ExperienceLevel.advanced:
        allowedDifficulty.addAll(DifficultyLevel.values);
    }

    return exercises.where((e) {
      return allowedEquipment.contains(e.equipment) &&
          !contraindicatedExerciseIds.contains(e.id) &&
          allowedDifficulty.contains(e.difficulty);
    }).toList();
  }

  List<String> _getSplitTemplate(UserProfile profile, ProgramRules rules) {
    final experienceKey = _toSnakeCaseUpper(profile.experienceLevel.name);
    final experienceRule = rules.experienceRules[experienceKey];
    if (experienceRule == null) {
      return [];
    }
    final splitType = experienceRule.splitType;
    final daysPerWeek = profile.daysPerWeek.clamp(1, experienceRule.maxDaysPerWeek);
    return rules.splitTemplates[splitType]?[daysPerWeek.toString()] ??
        rules.splitTemplates[splitType]?.values.first ??
        [];
  }

  Program _buildProgram(
    UserProfile profile,
    ProgramRules rules,
    List<Exercise> availableExercises,
    List<String> splitTemplate,
  ) {
    final experienceKey = _toSnakeCaseUpper(profile.experienceLevel.name);
    final goalKey = _toSnakeCaseUpper(profile.goal.name);
    final experienceRule = rules.experienceRules[experienceKey];
    final goalRule = rules.goalRules[goalKey];
    if (experienceRule == null || goalRule == null) {
      throw Exception('Missing rules for experience=$experienceKey or goal=$goalKey');
    }
    final durationKey = profile.sessionDuration.toString();
    final durationRule = rules.durationRules[durationKey] ?? rules.durationRules.values.firstOrNull;
    if (durationRule == null) {
      throw Exception('No duration rules found');
    }

    final daysPerWeek = splitTemplate.length;
    final maxExercises = durationRule.maxExercises;
    final sets = experienceRule.setsRange[0];
    final reps = goalRule.repRange;
    final restSeconds = goalRule.restSeconds;

    final programDays = <ProgramDay>[];
    var dayNumber = 1;

    for (final focus in splitTemplate) {
      if (focus == 'REST') {
        programDays.add(
          ProgramDay(
            id: 0,
            programId: 0,
            dayNumber: dayNumber++,
            focus: 'REST',
            isRestDay: true,
            exercises: [],
          ),
        );
        continue;
      }

      final exercises = _selectExercisesForDay(
        focus,
        availableExercises,
        maxExercises,
        sets,
        reps,
        restSeconds,
        rules,
      );

      programDays.add(
        ProgramDay(
          id: 0,
          programId: 0,
          dayNumber: dayNumber++,
          focus: focus,
          isRestDay: false,
          exercises: exercises,
        ),
      );
    }

    return Program(
      id: 0,
      name: _programName(profile.goal, daysPerWeek),
      weeksDuration: 4,
      daysPerWeek: daysPerWeek,
      days: programDays,
      createdAt: DateTime.now(),
      isActive: true,
    );
  }

  String _programName(Goal goal, int daysPerWeek) {
    final goalName = switch (goal) {
      Goal.loseWeight => 'Kilo Verme',
      Goal.buildMuscle => 'Kas Gelistirme',
      Goal.gainStrength => 'Kuvvet',
      Goal.generalHealth => 'Genel Saglik',
      Goal.mobility => 'Mobilite',
      Goal.pelvicHealth => 'Pelvik Saglik',
    };
    return '$goalName ($daysPerWeek gun)';
  }

  List<ProgramExercise> _selectExercisesForDay(
    String focus,
    List<Exercise> availableExercises,
    int maxExercises,
    int sets,
    String reps,
    int restSeconds,
    ProgramRules rules,
  ) {
    final muscleGroups = rules.muscleGroupFocus[focus] ?? [];
    final targetMuscles = <MuscleGroup>{};
    for (final m in muscleGroups) {
      try {
        targetMuscles.add(MuscleGroup.values.byName(_toCamelCase(m)));
      } catch (_) {
        // Skip unknown muscle groups
      }
    }

    if (targetMuscles.isEmpty) {
      return [];
    }

    final candidates = availableExercises.where((e) {
      return e.primaryMuscles.any((m) => targetMuscles.contains(m));
    }).toList();

    // Sort: compound first, then by priority
    candidates.sort((a, b) {
      if (a.isCompound != b.isCompound) {
        return b.isCompound ? 1 : -1;
      }
      return a.priority.compareTo(b.priority);
    });

    final selected = <ProgramExercise>[];
    final remaining = List<Exercise>.from(candidates);

    while (selected.length < maxExercises && remaining.isNotEmpty) {
      var index = 0;
      if (selected.isNotEmpty) {
        final lastPattern = selected.last.exercise.movementPattern;
        // Try to find an exercise with a different movement pattern
        for (var i = 0; i < remaining.length; i++) {
          if (remaining[i].movementPattern != lastPattern) {
            index = i;
            break;
          }
        }
      }

      final exercise = remaining.removeAt(index);
      selected.add(
        ProgramExercise(
          id: 0,
          dayId: 0,
          exercise: exercise,
          order: selected.length,
          sets: sets,
          reps: reps,
          restSeconds: restSeconds,
        ),
      );
    }

    return selected;
  }
}
