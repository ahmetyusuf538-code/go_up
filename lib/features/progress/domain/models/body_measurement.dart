import 'package:freezed_annotation/freezed_annotation.dart';
part 'body_measurement.freezed.dart';

@freezed
class BodyMeasurement with _$BodyMeasurement {
  const factory BodyMeasurement({
    required int id,
    required DateTime date,
    double? weight,
    double? waist,
    double? chest,
    double? arm,
    double? thigh,
    double? calf,
  }) = _BodyMeasurement;
}
