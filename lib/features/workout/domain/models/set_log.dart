import 'package:freezed_annotation/freezed_annotation.dart';

part 'set_log.freezed.dart';

@freezed
class SetLog with _$SetLog {
  const factory SetLog({
    required int id,
    required int sessionId,
    required String exerciseId,
    required int setNumber,
    required int reps,
    double? weight,
    String? difficulty,
    required bool completed,
    required DateTime completedAt,
  }) = _SetLog;
}
