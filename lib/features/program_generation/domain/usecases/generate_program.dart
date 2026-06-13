import 'dart:math';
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
    if (profile == null) throw Exception('Profil bulunamadi');

    final rules = await ProgramRulesLoader.load();
    final allExercises = await _exerciseRepository.getAllExercises();
    final filtered = _filterExercises(allExercises, profile, rules);
    final weeklyTemplate = _getSplitTemplate(profile, rules);

    if (weeklyTemplate.isEmpty) {
      throw Exception('Bu profilde program olusturulamadi');
    }

    final warmupExercises = allExercises
        .where((e) => e.category == ExerciseCategory.mobility && e.difficulty == DifficultyLevel.beginner)
        .take(5)
        .toList();
    final cooldownExercises = allExercises
        .where((e) => e.category == ExerciseCategory.mobility && e.priority >= 3)
        .take(5)
        .toList();

    final experienceKey = _key(profile.experienceLevel.name);
    final goalKey = _key(profile.goal.name);
    final experienceRule = rules.experienceRules[experienceKey];
    final goalRule = rules.goalRules[goalKey];
    final durationKey = profile.sessionDuration.toString();
    final durationRule = rules.durationRules[durationKey] ?? rules.durationRules.values.first;

    if (experienceRule == null || goalRule == null) {
      throw Exception('Program kurallari eksik');
    }

    final programDays = <ProgramDay>[];
    var dayNumber = 1;
    final totalWeeks = 4;

    for (var week = 1; week <= totalWeeks; week++) {
      final weekMultiplier = 1.0 + (week - 1) * 0.15;
      final weekSets = (experienceRule.setsRange[0] * weekMultiplier).round().clamp(2, 6);
      final weekReps = _adjustReps(goalRule.repRange, week, totalWeeks);

      for (final focus in weeklyTemplate) {
        if (focus == 'REST') {
          programDays.add(ProgramDay(
            id: 0, programId: 0, dayNumber: dayNumber++,
            focus: 'Dinlenme', isRestDay: true, exercises: [],
          ));
          continue;
        }

        final exercises = <ProgramExercise>[];
        var order = 0;

        // Warm-up
        if (warmupExercises.isNotEmpty) {
          final wu = warmupExercises[dayNumber % warmupExercises.length];
          exercises.add(ProgramExercise(
            id: 0, dayId: 0, exercise: wu, order: order++,
            sets: 1, reps: '30 sn', restSeconds: 15, phase: 'warmup',
          ));
        }

        // Main exercises
        final main = _selectExercisesForDay(
          focus, filtered, durationRule.maxExercises - 1,
          weekSets, weekReps, goalRule.restSeconds, rules,
        );
        for (final e in main) {
          exercises.add(e.copyWith(order: order++));
        }

        // Cool-down
        if (cooldownExercises.isNotEmpty) {
          final cd = cooldownExercises[dayNumber % cooldownExercises.length];
          exercises.add(ProgramExercise(
            id: 0, dayId: 0, exercise: cd, order: order++,
            sets: 1, reps: '30 sn', restSeconds: 0, phase: 'cooldown',
          ));
        }

        programDays.add(ProgramDay(
          id: 0, programId: 0, dayNumber: dayNumber++,
          focus: _weekLabel(week, focus), isRestDay: false,
          exercises: exercises,
        ));
      }
    }

    return Program(
      id: 0,
      name: _programName(profile.goal, weeklyTemplate.where((f) => f != 'REST').length),
      weeksDuration: totalWeeks,
      daysPerWeek: weeklyTemplate.where((f) => f != 'REST').length,
      days: programDays,
      createdAt: DateTime.now(),
      isActive: true,
    );
  }

  String _weekLabel(int week, String focus) {
    final w = ['Hafta 1', 'Hafta 2', 'Hafta 3', 'Hafta 4'][week - 1];
    final f = switch (focus) {
      'FULL_BODY' => 'Full Body',
      'UPPER' => 'Ust Vucut',
      'LOWER' => 'Alt Vucut',
      'PUSH' => 'Push',
      'PULL' => 'Pull',
      'LEGS' => 'Bacak',
      _ => focus,
    };
    return '$w - $f';
  }

  String _adjustReps(String baseReps, int week, int totalWeeks) {
    final parts = baseReps.split('-');
    if (parts.length != 2) return baseReps;
    final low = int.tryParse(parts[0]) ?? 8;
    final high = int.tryParse(parts[1]) ?? 12;
    if (week <= 2) return '$low-$high';
    return '${max(4, low - 2)}-${max(6, high - 2)}';
  }

  List<ProgramExercise> _selectExercisesForDay(
    String focus, List<Exercise> available, int maxCount,
    int sets, String reps, int restSeconds, ProgramRules rules,
  ) {
    final muscleKeys = rules.muscleGroupFocus[focus] ?? [];
    final targetMuscles = <MuscleGroup>{};
    for (final m in muscleKeys) {
      try { targetMuscles.add(MuscleGroup.values.byName(_camel(m))); } catch (_) {}
    }
    if (targetMuscles.isEmpty) return [];

    final candidates = available.where((e) =>
      e.primaryMuscles.any((m) => targetMuscles.contains(m))
    ).toList();

    candidates.sort((a, b) {
      if (a.isCompound != b.isCompound) return b.isCompound ? 1 : -1;
      return a.priority.compareTo(b.priority);
    });

    final selected = <ProgramExercise>[];
    final remaining = List<Exercise>.from(candidates);

    while (selected.length < maxCount && remaining.isNotEmpty) {
      var idx = 0;
      if (selected.isNotEmpty) {
        final last = selected.last.exercise.movementPattern;
        for (var i = 0; i < remaining.length; i++) {
          if (remaining[i].movementPattern != last) { idx = i; break; }
        }
      }
      final ex = remaining.removeAt(idx);
      selected.add(ProgramExercise(
        id: 0, dayId: 0, exercise: ex, order: selected.length,
        sets: sets, reps: reps, restSeconds: restSeconds, phase: 'main',
      ));
    }
    return selected;
  }

  List<Exercise> _filterExercises(List<Exercise> exercises, UserProfile profile, ProgramRules rules) {
    final locationKey = _key(profile.location.name);
    final locationRule = rules.locationRules[locationKey];
    if (locationRule == null) throw Exception('Location rule not found');

    final allowedEquipment = <EquipmentType>{};
    for (final e in locationRule.allowedEquipment) {
      try { allowedEquipment.add(EquipmentType.values.byName(_camel(e))); } catch (_) {}
    }

    final contraindicated = <String>{};
    for (final bp in profile.painRegions) {
      final ids = rules.safetyRules.painContraindications[_key(bp.name)] ?? [];
      contraindicated.addAll(ids);
    }

    final allowedDifficulty = switch (profile.experienceLevel) {
      ExperienceLevel.beginner => [DifficultyLevel.beginner],
      ExperienceLevel.intermediate => [DifficultyLevel.beginner, DifficultyLevel.intermediate],
      ExperienceLevel.advanced => DifficultyLevel.values,
    };

    return exercises.where((e) =>
      allowedEquipment.contains(e.equipment) &&
      !contraindicated.contains(e.id) &&
      allowedDifficulty.contains(e.difficulty)
    ).toList();
  }

  List<String> _getSplitTemplate(UserProfile profile, ProgramRules rules) {
    final key = _key(profile.experienceLevel.name);
    final rule = rules.experienceRules[key];
    if (rule == null) return [];
    final days = profile.daysPerWeek.clamp(1, rule.maxDaysPerWeek);
    return rules.splitTemplates[rule.splitType]?[days.toString()] ??
           rules.splitTemplates[rule.splitType]?.values.first ?? [];
  }

  String _programName(Goal goal, int daysPerWeek) {
    final name = switch (goal) {
      Goal.loseWeight => 'Kilo Verme',
      Goal.buildMuscle => 'Kas Gelistirme',
      Goal.gainStrength => 'Kuvvet',
      Goal.generalHealth => 'Genel Saglik',
      Goal.mobility => 'Mobilite',
      Goal.pelvicHealth => 'Pelvik Saglik',
    };
    return '$name ($daysPerWeek gun)';
  }

  String _key(String camel) => camel.replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m.group(0)}').toUpperCase();
  String _camel(String snake) {
    final parts = snake.toLowerCase().split('_');
    return parts.isEmpty ? '' : parts[0] + parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
  }
}
