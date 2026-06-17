import 'dart:math';
import '../../../../core/domain/enums.dart';
import '../../../adaptation/domain/models/exercise_adaptation.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../models/program.dart';
import '../models/program_day.dart';
import '../models/program_exercise.dart';
import 'exercise_selector.dart';
import 'program_config.dart';
import 'rules/activity_rules.dart';
import 'rules/duration_rules.dart';
import 'rules/experience_rules.dart';
import 'rules/goal_rules.dart';
import 'rules/split_rules.dart';

class ProgramBuilder {
  Program build(UserProfile profile, List<Exercise> filteredExercises,
      {Map<String, ExerciseAdaptation>? adaptations}) {
    final selector = ExerciseSelector(filteredExercises,
        adaptations: adaptations);
    final warmupExercises = selector.warmupCandidates;
    final cooldownExercises = selector.cooldownCandidates;

    final exp = ExperienceRules.get(profile.experienceLevel);
    final goal = GoalRules.get(profile.goal);
    final activityMultiplier =
        ActivityRules.getMultiplier(profile.activityLevel);
    final maxExercises =
        DurationRules.getMaxExercises(profile.sessionDuration);
    final maxSetsEx =
        DurationRules.getMaxSetsPerExercise(profile.sessionDuration);

    final splitType = ExperienceRules.getSplitType(profile.experienceLevel);
    final clampedDays =
        profile.daysPerWeek.clamp(1, exp.maxDaysPerWeek);
    final template = SplitRules.getTemplate(splitType, clampedDays);

    if (template.isEmpty) {
      throw Exception('Bu gun sayisi icin uygun split bulunamadi');
    }

    final workoutDayCount = template.where((f) => f != 'REST').length;
    final days = <ProgramDay>[];
    var dayNumber = 1;

    for (var week = 1; week <= ProgramConfig.totalWeeks; week++) {
      final weekMultiplier =
          (1.0 + (week - 1) * ProgramConfig.weekProgression) *
              activityMultiplier;
      final baseSets = exp.setsRange[0];
      final weekSets = (baseSets * weekMultiplier)
          .ceil()
          .clamp(ProgramConfig.minSets, maxSetsEx);
      final weekReps = _adjustReps(goal.repsRange, week);

      for (final focus in template) {
        if (focus == 'REST') {
          days.add(ProgramDay(
            id: 0,
            programId: 0,
            dayNumber: dayNumber++,
            focus: 'Dinlenme',
            isRestDay: true,
            exercises: [],
          ));
          continue;
        }

        final exercises = <ProgramExercise>[];
        var order = 0;

        if (warmupExercises.isNotEmpty) {
          final idx = dayNumber % warmupExercises.length;
          exercises.add(ProgramExercise(
            id: 0,
            dayId: 0,
            exercise: warmupExercises[idx],
            order: order++,
            sets: 1,
            reps: ProgramConfig.warmupReps,
            restSeconds: ProgramConfig.warmupDurationSec,
            phase: 'warmup',
          ));
        }

        final mainExercises = selector.selectForDay(
          focus,
          (maxExercises - 2).clamp(1, 99),
          weekSets,
          weekReps,
          goal.restSeconds,
        );
        for (final me in mainExercises) {
          exercises.add(me.copyWith(order: order++));
        }

        if (cooldownExercises.isNotEmpty) {
          final idx = dayNumber % cooldownExercises.length;
          exercises.add(ProgramExercise(
            id: 0,
            dayId: 0,
            exercise: cooldownExercises[idx],
            order: order++,
            sets: 1,
            reps: ProgramConfig.cooldownReps,
            restSeconds: 0,
            phase: 'cooldown',
          ));
        }

        days.add(ProgramDay(
          id: 0,
          programId: 0,
          dayNumber: dayNumber++,
          focus: _weekLabel(week, focus),
          isRestDay: false,
          exercises: exercises,
        ));
      }
    }

    return Program(
      id: 0,
      name: _programName(profile.goal, workoutDayCount),
      weeksDuration: ProgramConfig.totalWeeks,
      daysPerWeek: workoutDayCount,
      days: days,
      createdAt: DateTime.now(),
      status: ProgramStatus.active,
    );
  }

  String _adjustReps(String baseReps, int week) {
    final parts = baseReps.split('-');
    if (parts.length != 2) return baseReps;
    final low = int.tryParse(parts[0]) ?? 8;
    final high = int.tryParse(parts[1]) ?? 12;
    if (week <= 2) return '$low-$high';
    return '${max(4, low - 2)}-${max(6, high - 2)}';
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
}
