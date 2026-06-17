import 'package:freezed_annotation/freezed_annotation.dart';
import 'program_day.dart';

part 'program.freezed.dart';

enum ProgramStatus { active, completed, archived }

@freezed
class Program with _$Program {
  const factory Program({
    required int id,
    required String name,
    required int weeksDuration,
    required int daysPerWeek,
    required List<ProgramDay> days,
    required DateTime createdAt,
    @Default(ProgramStatus.active) ProgramStatus status,
    DateTime? completedAt,
  }) = _Program;
}
