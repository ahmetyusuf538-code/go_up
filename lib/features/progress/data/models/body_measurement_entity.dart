import 'package:isar/isar.dart';

part 'body_measurement_entity.g.dart';

@Collection()
class BodyMeasurementEntity {
  Id id = Isar.autoIncrement;
  late DateTime date;
  double? weight;
  double? waist;
  double? chest;
  double? arm;
  double? thigh;
  double? calf;
}
