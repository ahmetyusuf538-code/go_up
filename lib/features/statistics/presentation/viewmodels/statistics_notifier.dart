import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/statistics_repository_io.dart';
import '../../data/services/statistics_service_impl.dart';
import '../../domain/models/workout_analytics.dart';
import '../../domain/repositories/statistics_repository.dart';
import '../../domain/services/statistics_service.dart';
import '../../../workout/domain/models/workout_session.dart';

final statisticsRepoProvider = Provider<StatisticsRepository>((ref) {
  return StatisticsRepositoryImpl();
});

final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  final repo = ref.watch(statisticsRepoProvider);
  return StatisticsServiceImpl(repository: repo);
});

final workoutHistoryProvider =
    FutureProvider<List<WorkoutSession>>((ref) async {
  final service = ref.watch(statisticsServiceProvider);
  return service.getHistory();
});

final workoutAnalyticsProvider = FutureProvider<WorkoutAnalytics>((ref) async {
  final service = ref.watch(statisticsServiceProvider);
  return service.getAnalytics();
});
