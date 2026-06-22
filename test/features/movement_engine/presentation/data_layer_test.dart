import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/movement_engine/domain/models/movement_params.dart';
import 'package:go_up/features/movement_engine/data/models/exercise_log.dart';
import 'package:go_up/features/movement_engine/data/helpers/performance_calculator.dart';
import 'package:go_up/features/movement_engine/data/repositories/in_memory_history_repository.dart';
import 'package:go_up/features/movement_engine/presentation/painters/performance_chart_painter.dart';

void main() {
  group('ExerciseLog', () {
    test('creates immutable log with all fields', () {
      final log = ExerciseLog(
        id: '1',
        templateId: 'SquatTemplate',
        completedReps: 8,
        targetReps: 10,
        totalDurationSeconds: 24,
        performanceScore: 80.0,
        params: const MovementParams(depth: 0.8),
        timestamp: DateTime(2026),
      );
      expect(log.completedReps, 8);
      expect(log.performanceScore, 80.0);
    });
  });

  group('PerformanceCalculator', () {
    test('100% completion with normal depth', () {
      final score = PerformanceCalculator.calculate(
        completedReps: 10,
        targetReps: 10,
        params: const MovementParams(depth: 0.5),
        isCyclic: true,
      );
      expect(score, closeTo(105.0, 0.1));
    });

    test('50% completion', () {
      final score = PerformanceCalculator.calculate(
        completedReps: 5,
        targetReps: 10,
        params: const MovementParams(depth: 0.5),
        isCyclic: true,
      );
      expect(score, closeTo(52.5, 0.1));
    });

    test('deep depth gives bonus', () {
      final normal = PerformanceCalculator.calculate(
        completedReps: 10,
        targetReps: 10,
        params: const MovementParams(depth: 0.0),
        isCyclic: true,
      );
      final deep = PerformanceCalculator.calculate(
        completedReps: 10,
        targetReps: 10,
        params: const MovementParams(depth: 1.0),
        isCyclic: true,
      );
      expect(deep, greaterThan(normal));
    });

    test('zero target returns zero', () {
      expect(
        PerformanceCalculator.calculate(
          completedReps: 5,
          targetReps: 0,
          params: const MovementParams(),
          isCyclic: true,
        ),
        0.0,
      );
    });
  });

  group('InMemoryHistoryRepository', () {
    test('save and retrieve logs', () async {
      final repo = InMemoryHistoryRepository();
      final log = ExerciseLog(
        id: '1',
        templateId: 'SquatTemplate',
        completedReps: 10,
        targetReps: 10,
        totalDurationSeconds: 30,
        performanceScore: 100.0,
        params: const MovementParams(),
        timestamp: DateTime.now(),
      );
      await repo.saveLog(log);
      final all = await repo.getAllLogs();
      expect(all.length, 1);
    });

    test('filter by template', () async {
      final repo = InMemoryHistoryRepository();
      await repo.saveLog(ExerciseLog(
        id: '1',
        templateId: 'SquatTemplate',
        completedReps: 10,
        targetReps: 10,
        totalDurationSeconds: 30,
        performanceScore: 100.0,
        params: const MovementParams(),
        timestamp: DateTime.now(),
      ));
      await repo.saveLog(ExerciseLog(
        id: '2',
        templateId: 'PlankTemplate',
        completedReps: 1,
        targetReps: 1,
        totalDurationSeconds: 30,
        performanceScore: 90.0,
        params: const MovementParams(),
        timestamp: DateTime.now(),
      ));
      final squatLogs = await repo.getLogsByTemplate('SquatTemplate');
      expect(squatLogs.length, 1);
    });

    test('total volume calculation', () async {
      final repo = InMemoryHistoryRepository();
      await repo.saveLog(ExerciseLog(
        id: '1',
        templateId: 'SquatTemplate',
        completedReps: 10,
        targetReps: 10,
        totalDurationSeconds: 30,
        performanceScore: 100.0,
        params: const MovementParams(),
        timestamp: DateTime.now(),
      ));
      await repo.saveLog(ExerciseLog(
        id: '2',
        templateId: 'SquatTemplate',
        completedReps: 8,
        targetReps: 10,
        totalDurationSeconds: 24,
        performanceScore: 80.0,
        params: const MovementParams(),
        timestamp: DateTime.now(),
      ));
      final volume = await repo.getTotalVolumeByTemplate('SquatTemplate');
      expect(volume, 18.0);
    });
  });

  group('PerformanceChartPainter', () {
    test('shouldRepaint returns false for same logs', () {
      final logs = [
        ExerciseLog(
          id: '1',
          templateId: 'S',
          completedReps: 10,
          targetReps: 10,
          totalDurationSeconds: 30,
          performanceScore: 100.0,
          params: const MovementParams(),
          timestamp: DateTime.now(),
        ),
      ];
      final p1 =
          PerformanceChartPainter(logs: logs, lineColor: Colors.blue);
      final p2 =
          PerformanceChartPainter(logs: logs, lineColor: Colors.blue);
      expect(p1.shouldRepaint(p2), false);
    });

    test('shouldRepaint returns true for different logs', () {
      final p1 = PerformanceChartPainter(logs: [], lineColor: Colors.blue);
      final p2 = PerformanceChartPainter(
        logs: [
          ExerciseLog(
            id: '1',
            templateId: 'S',
            completedReps: 10,
            targetReps: 10,
            totalDurationSeconds: 30,
            performanceScore: 100.0,
            params: const MovementParams(),
            timestamp: DateTime.now(),
          ),
        ],
        lineColor: Colors.blue,
      );
      expect(p1.shouldRepaint(p2), true);
    });

    testWidgets('paints without error', (tester) async {
      final logs = [
        ExerciseLog(
          id: '1',
          templateId: 'S',
          completedReps: 10,
          targetReps: 10,
          totalDurationSeconds: 30,
          performanceScore: 80.0,
          params: const MovementParams(),
          timestamp: DateTime.now(),
        ),
      ];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 200,
            child: CustomPaint(
              painter: PerformanceChartPainter(
                logs: logs,
                lineColor: const Color(0xFF3B82F6),
              ),
            ),
          ),
        ),
      ));
    });
  });
}
