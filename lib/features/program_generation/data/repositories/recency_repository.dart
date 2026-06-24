import 'dart:convert';
import '../../../../core/data/json_store.dart';
import '../../domain/services/recency_tracker.dart';

class RecencyRepository {
  static const _collection = 'recency_state';
  static const _key = 'default';

  static Future<RecencyTracker> load() async {
    final raw = await JsonStore.get(_collection, _key);
    if (raw == null) return RecencyTracker();

    final tracker = RecencyTracker();
    final data = jsonDecode(raw['data'] as String) as Map<String, dynamic>;
    final lastSeen = Map<String, int>.from(
      (data['lastSeen'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(k, v as int),
      ) ?? {},
    );
    final lastSeenWeek = Map<String, int>.from(
      (data['lastSeenWeek'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(k, v as int),
      ) ?? {},
    );
    final sessionIndex = data['sessionIndex'] as int? ?? 0;
    final weekIndex = data['weekIndex'] as int? ?? 0;
    tracker.restore(lastSeen, sessionIndex,
        weekIndex: weekIndex, lastSeenWeek: lastSeenWeek);
    return tracker;
  }

  static Future<void> save(RecencyTracker tracker) async {
    final data = jsonEncode({
      'lastSeen': tracker.lastSeenMap,
      'lastSeenWeek': tracker.lastSeenWeekMap,
      'sessionIndex': tracker.sessionIndex,
      'weekIndex': tracker.weekIndex,
    });
    await JsonStore.put(_collection, _key, {'data': data});
  }
}
