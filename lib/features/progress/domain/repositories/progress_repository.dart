import '../models/body_measurement.dart';

abstract class ProgressRepository {
  Future<List<BodyMeasurement>> getAllMeasurements();
  Future<BodyMeasurement?> getLatestMeasurement();
  Future<void> saveMeasurement(BodyMeasurement measurement);
}
