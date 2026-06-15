import '../../../../../core/domain/enums.dart';
import '../program_config.dart';

class SplitRules {
  SplitRules._();

  static List<String> getTemplate(SplitType splitType, int daysPerWeek) {
    final typeKey = _toUpperSnake(splitType.name);
    final dayKey = daysPerWeek.toString();
    return ProgramConfig.splitTemplates[typeKey]?[dayKey] ??
        ProgramConfig.splitTemplates[typeKey]?.values.firstOrNull ??
        [];
  }

  static List<String> getMuscleGroupKeys(String focus) =>
      ProgramConfig.muscleGroupFocus[focus] ?? [];

  static String _toUpperSnake(String camel) => camel
      .replaceAllMapped(
          RegExp(r'[A-Z]'), (m) => '_${m.group(0)}')
      .toUpperCase();
}
