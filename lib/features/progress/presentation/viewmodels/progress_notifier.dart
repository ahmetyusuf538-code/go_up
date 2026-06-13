import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../domain/models/body_measurement.dart';
import '../../domain/repositories/progress_repository.dart';

final allMeasurementsProvider = FutureProvider<List<BodyMeasurement>>((ref) async {
  final repository = ProgressRepositoryImpl();
  return repository.getAllMeasurements();
});

final progressNotifierProvider =
    StateNotifierProvider<ProgressNotifier, AsyncValue<void>>((ref) {
  return ProgressNotifier(
    repository: ProgressRepositoryImpl(),
  );
});

class ProgressNotifier extends StateNotifier<AsyncValue<void>> {
  final ProgressRepository _repository;

  ProgressNotifier({required ProgressRepository repository})
      : _repository = repository,
        super(const AsyncValue.data(null));

  Future<void> saveMeasurement(BodyMeasurement measurement) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveMeasurement(measurement);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
