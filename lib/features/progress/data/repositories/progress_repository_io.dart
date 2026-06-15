import '../../../../core/data/json_store.dart';
import '../../domain/models/body_measurement.dart';
import '../../domain/repositories/progress_repository.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  static const _collection = 'measurements';

  @override
  Future<List<BodyMeasurement>> getAllMeasurements() async {
    final items = await JsonStore.getAll(_collection);
    return items.map(_fromJson).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<BodyMeasurement?> getLatestMeasurement() async {
    final items = await getAllMeasurements();
    return items.isNotEmpty ? items.first : null;
  }

  @override
  Future<void> saveMeasurement(BodyMeasurement measurement) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    final json = _toJson(measurement);
    json['id'] = id;
    await JsonStore.put(_collection, id, json);
  }

  Map<String, dynamic> _toJson(BodyMeasurement m) => {
    'id': m.id, 'date': m.date.toIso8601String(),
    'weight': m.weight, 'waist': m.waist, 'chest': m.chest,
    'arm': m.arm, 'thigh': m.thigh, 'calf': m.calf,
  };

  BodyMeasurement _fromJson(Map<String, dynamic> j) => BodyMeasurement(
    id: j['id'] as int, date: DateTime.parse(j['date'] as String),
    weight: j['weight'] as double?, waist: j['waist'] as double?,
    chest: j['chest'] as double?, arm: j['arm'] as double?,
    thigh: j['thigh'] as double?, calf: j['calf'] as double?,
  );
}
