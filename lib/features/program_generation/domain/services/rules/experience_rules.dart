import '../../../../../core/domain/enums.dart';
import '../program_config.dart';

class ExperienceRules {
  ExperienceRules._();

  static ({
    int maxDaysPerWeek,
    List<int> setsRange,
    int restSeconds,
  }) get(ExperienceLevel level) => switch (level) {
        ExperienceLevel.beginner => (
            maxDaysPerWeek: ProgramConfig.beginnerMaxDays,
            setsRange: ProgramConfig.beginnerSetsRange,
            restSeconds: ProgramConfig.beginnerRest),
        ExperienceLevel.intermediate => (
            maxDaysPerWeek: ProgramConfig.intermediateMaxDays,
            setsRange: ProgramConfig.intermediateSetsRange,
            restSeconds: ProgramConfig.intermediateRest),
        ExperienceLevel.advanced => (
            maxDaysPerWeek: ProgramConfig.advancedMaxDays,
            setsRange: ProgramConfig.advancedSetsRange,
            restSeconds: ProgramConfig.advancedRest),
      };

  static SplitType getSplitType(ExperienceLevel level) => switch (level) {
        ExperienceLevel.beginner => SplitType.fullBody,
        ExperienceLevel.intermediate => SplitType.upperLower,
        ExperienceLevel.advanced => SplitType.pushPullLegs,
      };
}
