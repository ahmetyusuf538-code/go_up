// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'program_rules.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProgramRulesImpl _$$ProgramRulesImplFromJson(Map<String, dynamic> json) =>
    _$ProgramRulesImpl(
      experienceRules: (json['experienceRules'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, ExperienceConfig.fromJson(e as Map<String, dynamic>)),
      ),
      goalRules: (json['goalRules'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, GoalConfig.fromJson(e as Map<String, dynamic>)),
      ),
      locationRules: (json['locationRules'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, LocationConfig.fromJson(e as Map<String, dynamic>)),
      ),
      durationRules: (json['durationRules'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, DurationConfig.fromJson(e as Map<String, dynamic>)),
      ),
      safetyRules:
          SafetyConfig.fromJson(json['safetyRules'] as Map<String, dynamic>),
      splitTemplates: (json['splitTemplates'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(
            k,
            (e as Map<String, dynamic>).map(
              (k, e) => MapEntry(
                  k, (e as List<dynamic>).map((e) => e as String).toList()),
            )),
      ),
      muscleGroupFocus: (json['muscleGroupFocus'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ),
    );

Map<String, dynamic> _$$ProgramRulesImplToJson(_$ProgramRulesImpl instance) =>
    <String, dynamic>{
      'experienceRules': instance.experienceRules,
      'goalRules': instance.goalRules,
      'locationRules': instance.locationRules,
      'durationRules': instance.durationRules,
      'safetyRules': instance.safetyRules,
      'splitTemplates': instance.splitTemplates,
      'muscleGroupFocus': instance.muscleGroupFocus,
    };

_$ExperienceConfigImpl _$$ExperienceConfigImplFromJson(
        Map<String, dynamic> json) =>
    _$ExperienceConfigImpl(
      maxDaysPerWeek: (json['maxDaysPerWeek'] as num).toInt(),
      setsRange: (json['setsRange'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      repsRange: json['repsRange'] as String,
      restSeconds: (json['restSeconds'] as num).toInt(),
      splitType: json['splitType'] as String,
    );

Map<String, dynamic> _$$ExperienceConfigImplToJson(
        _$ExperienceConfigImpl instance) =>
    <String, dynamic>{
      'maxDaysPerWeek': instance.maxDaysPerWeek,
      'setsRange': instance.setsRange,
      'repsRange': instance.repsRange,
      'restSeconds': instance.restSeconds,
      'splitType': instance.splitType,
    };

_$GoalConfigImpl _$$GoalConfigImplFromJson(Map<String, dynamic> json) =>
    _$GoalConfigImpl(
      repRange: json['repRange'] as String,
      restSeconds: (json['restSeconds'] as num).toInt(),
      includeCardio: json['includeCardio'] as bool? ?? false,
    );

Map<String, dynamic> _$$GoalConfigImplToJson(_$GoalConfigImpl instance) =>
    <String, dynamic>{
      'repRange': instance.repRange,
      'restSeconds': instance.restSeconds,
      'includeCardio': instance.includeCardio,
    };

_$LocationConfigImpl _$$LocationConfigImplFromJson(Map<String, dynamic> json) =>
    _$LocationConfigImpl(
      allowedEquipment: (json['allowedEquipment'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$$LocationConfigImplToJson(
        _$LocationConfigImpl instance) =>
    <String, dynamic>{
      'allowedEquipment': instance.allowedEquipment,
    };

_$DurationConfigImpl _$$DurationConfigImplFromJson(Map<String, dynamic> json) =>
    _$DurationConfigImpl(
      maxExercises: (json['maxExercises'] as num).toInt(),
      maxSetsPerExercise: (json['maxSetsPerExercise'] as num).toInt(),
    );

Map<String, dynamic> _$$DurationConfigImplToJson(
        _$DurationConfigImpl instance) =>
    <String, dynamic>{
      'maxExercises': instance.maxExercises,
      'maxSetsPerExercise': instance.maxSetsPerExercise,
    };

_$SafetyConfigImpl _$$SafetyConfigImplFromJson(Map<String, dynamic> json) =>
    _$SafetyConfigImpl(
      painContraindications:
          (json['painContraindications'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ),
    );

Map<String, dynamic> _$$SafetyConfigImplToJson(_$SafetyConfigImpl instance) =>
    <String, dynamic>{
      'painContraindications': instance.painContraindications,
    };
