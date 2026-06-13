import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_rules.freezed.dart';
part 'program_rules.g.dart';

@freezed
class ProgramRules with _$ProgramRules {
  const factory ProgramRules({
    required Map<String, ExperienceConfig> experienceRules,
    required Map<String, GoalConfig> goalRules,
    required Map<String, LocationConfig> locationRules,
    required Map<String, DurationConfig> durationRules,
    required SafetyConfig safetyRules,
    required Map<String, Map<String, List<String>>> splitTemplates,
    required Map<String, List<String>> muscleGroupFocus,
  }) = _ProgramRules;

  factory ProgramRules.fromJson(Map<String, dynamic> json) =>
      _$ProgramRulesFromJson(json);
}

@freezed
class ExperienceConfig with _$ExperienceConfig {
  const factory ExperienceConfig({
    required int maxDaysPerWeek,
    required List<int> setsRange,
    required String repsRange,
    required int restSeconds,
    required String splitType,
  }) = _ExperienceConfig;

  factory ExperienceConfig.fromJson(Map<String, dynamic> json) =>
      _$ExperienceConfigFromJson(json);
}

@freezed
class GoalConfig with _$GoalConfig {
  const factory GoalConfig({
    required String repRange,
    required int restSeconds,
    @Default(false) bool includeCardio,
  }) = _GoalConfig;

  factory GoalConfig.fromJson(Map<String, dynamic> json) =>
      _$GoalConfigFromJson(json);
}

@freezed
class LocationConfig with _$LocationConfig {
  const factory LocationConfig({
    required List<String> allowedEquipment,
  }) = _LocationConfig;

  factory LocationConfig.fromJson(Map<String, dynamic> json) =>
      _$LocationConfigFromJson(json);
}

@freezed
class DurationConfig with _$DurationConfig {
  const factory DurationConfig({
    required int maxExercises,
    required int maxSetsPerExercise,
  }) = _DurationConfig;

  factory DurationConfig.fromJson(Map<String, dynamic> json) =>
      _$DurationConfigFromJson(json);
}

@freezed
class SafetyConfig with _$SafetyConfig {
  const factory SafetyConfig({
    required Map<String, List<String>> painContraindications,
  }) = _SafetyConfig;

  factory SafetyConfig.fromJson(Map<String, dynamic> json) =>
      _$SafetyConfigFromJson(json);
}
