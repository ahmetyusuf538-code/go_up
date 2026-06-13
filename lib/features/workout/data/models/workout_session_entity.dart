import 'package:isar/isar.dart';

part 'workout_session_entity.g.dart';

@Collection()
class WorkoutSessionEntity {
  Id id = Isar.autoIncrement;
  late int programId;
  late int dayId;
  late DateTime startedAt;
  DateTime? completedAt;
  late bool isCompleted;
  late int durationSeconds;
  late int totalSetsCompleted;
}
