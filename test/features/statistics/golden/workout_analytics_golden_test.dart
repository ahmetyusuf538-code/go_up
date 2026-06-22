import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/statistics/domain/services/workout_analytics_engine.dart';
import 'package:go_up/features/workout/domain/models/set_log.dart';
import 'package:go_up/features/workout/domain/models/workout_session.dart';

void main() {
  test('golden analytics fixture', () {
    final base = '${Directory.current.path}/test/features/statistics/golden';
    final sessionsJson = jsonDecode(File('$base/sessions.json').readAsStringSync()) as List<dynamic>;
    final logsJson = jsonDecode(File('$base/set_logs.json').readAsStringSync()) as List<dynamic>;
    final nowJson = jsonDecode(File('$base/now.json').readAsStringSync()) as Map<String, dynamic>;

    final sessions = sessionsJson.map((j) => _sessionFromJson(j as Map<String, dynamic>)).toList();
    final logs = logsJson.map((j) => _setLogFromJson(j as Map<String, dynamic>)).toList();
    final now = DateTime(nowJson['year'] as int, nowJson['month'] as int, nowJson['day'] as int);

    final analytics = WorkoutAnalyticsEngine.fromSessionsAndLogs(sessions, logs, now);
    final actual = {
      'totalWorkouts': analytics.totalWorkouts,
      'completedWorkouts': analytics.completedWorkouts,
      'completionRate': analytics.completionRate,
      'currentStreak': analytics.currentStreak,
      'longestStreak': analytics.longestStreak,
      'totalSets': analytics.totalSets,
      'totalDurationSeconds': analytics.totalDurationSeconds,
      'difficultyCounts': analytics.difficultyCounts,
      'topExercises': analytics.topExercises.map((e) => {'exerciseId': e.exerciseId, 'count': e.count}).toList(),
    };

    final expectedFile = File('$base/expected_analytics.json');
    if (!expectedFile.existsSync()) {
      if (Platform.environment['GOLDEN_UPDATE'] != 'true') {
        fail('Expected analytics file did not exist. Run with GOLDEN_UPDATE=true to generate it.');
      }
      expectedFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(actual));
      fail('Generated expected_analytics.json. Review and commit it.');
    }

    final expected = jsonDecode(expectedFile.readAsStringSync()) as Map<String, dynamic>;
    expect(actual, equals(expected));
  });
}

WorkoutSession _sessionFromJson(Map<String, dynamic> j) => WorkoutSession(
      id: j['id'] as int,
      programId: j['programId'] as int,
      dayId: j['dayId'] as int,
      startedAt: DateTime.parse(j['startedAt'] as String),
      completedAt: j['completedAt'] != null ? DateTime.parse(j['completedAt'] as String) : null,
      isCompleted: j['isCompleted'] as bool,
      durationSeconds: j['durationSeconds'] as int,
      totalSetsCompleted: (j['totalSetsCompleted'] as int?) ?? 0,
      setLogs: [],
    );

SetLog _setLogFromJson(Map<String, dynamic> j) => SetLog(
      id: j['id'] as int,
      sessionId: j['sessionId'] as int,
      exerciseId: j['exerciseId'] as String,
      setNumber: j['setNumber'] as int,
      reps: j['reps'] as int,
      weight: (j['weight'] as num?)?.toDouble(),
      difficulty: j['difficulty'] as String?,
      completed: j['completed'] as bool,
      completedAt: DateTime.parse(j['completedAt'] as String),
    );
