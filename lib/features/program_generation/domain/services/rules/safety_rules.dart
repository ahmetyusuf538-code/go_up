import '../../../../../core/domain/enums.dart';
import '../program_config.dart';

class SafetyRules {
  SafetyRules._();

  static Set<String> getContraindicatedExerciseIds(
      List<BodyPart> painRegions) {
    final ids = <String>{};
    for (final part in painRegions) {
      final key = part.name
          .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m.group(0)}')
          .toUpperCase();
      ids.addAll(ProgramConfig.painContraindications[key] ?? []);
    }
    return ids;
  }

  static List<DifficultyLevel> getAllowedDifficulties(
      ExperienceLevel level) =>
      switch (level) {
        ExperienceLevel.beginner => [DifficultyLevel.beginner],
        ExperienceLevel.intermediate =>
          [DifficultyLevel.beginner, DifficultyLevel.intermediate],
        ExperienceLevel.advanced => DifficultyLevel.values,
      };
}
