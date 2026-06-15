import '../../../../../core/domain/enums.dart';
import '../program_config.dart';

class GoalRules {
  GoalRules._();

  static ({String repsRange, int restSeconds}) get(Goal goal) =>
      switch (goal) {
        Goal.loseWeight => (
            repsRange: ProgramConfig.loseWeightReps,
            restSeconds: ProgramConfig.loseWeightRest),
        Goal.buildMuscle => (
            repsRange: ProgramConfig.buildMuscleReps,
            restSeconds: ProgramConfig.buildMuscleRest),
        Goal.gainStrength => (
            repsRange: ProgramConfig.gainStrengthReps,
            restSeconds: ProgramConfig.gainStrengthRest),
        Goal.generalHealth => (
            repsRange: ProgramConfig.generalHealthReps,
            restSeconds: ProgramConfig.generalHealthRest),
        Goal.mobility => (
            repsRange: ProgramConfig.mobilityReps,
            restSeconds: ProgramConfig.mobilityRest),
        Goal.pelvicHealth => (
            repsRange: ProgramConfig.pelvicHealthReps,
            restSeconds: ProgramConfig.pelvicHealthRest),
      };
}
