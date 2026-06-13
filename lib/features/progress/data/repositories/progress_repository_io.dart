import 'package:isar/isar.dart';
import '../../../../core/data/isar_database.dart';
import '../../domain/models/body_measurement.dart';
import '../../domain/repositories/progress_repository.dart';
import '../models/body_measurement_entity.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  @override
  Future<List<BodyMeasurement>> getAllMeasurements() async {
    final isar = await IsarDatabase.instance;
    final entities = await isar.bodyMeasurementEntitys
        .where()
        .sortByDateDesc()
        .findAll();
    return entities.map(_mapToDomain).toList();
  }

  @override
  Future<BodyMeasurement?> getLatestMeasurement() async {
    final isar = await IsarDatabase.instance;
    final entity = await isar.bodyMeasurementEntitys
        .where()
        .sortByDateDesc()
        .findFirst();
    if (entity == null) return null;
    return _mapToDomain(entity);
  }

  @override
  Future<void> saveMeasurement(BodyMeasurement measurement) async {
    final isar = await IsarDatabase.instance;
    final entity = _mapToEntity(measurement);
    await isar.writeTxn(() async {
      await isar.bodyMeasurementEntitys.put(entity);
    });
  }

  BodyMeasurement _mapToDomain(BodyMeasurementEntity e) {
    return BodyMeasurement(
      id: e.id,
      date: e.date,
      weight: e.weight,
      waist: e.waist,
      chest: e.chest,
      arm: e.arm,
      thigh: e.thigh,
      calf: e.calf,
    );
  }

  BodyMeasurementEntity _mapToEntity(BodyMeasurement m) {
    return BodyMeasurementEntity()
      ..id = m.id
      ..date = m.date
      ..weight = m.weight
      ..waist = m.waist
      ..chest = m.chest
      ..arm = m.arm
      ..thigh = m.thigh
      ..calf = m.calf;
  }
}
