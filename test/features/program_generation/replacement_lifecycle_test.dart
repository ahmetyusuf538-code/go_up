import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/data/json_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_up/features/program_generation/data/repositories/program_memory_repository_io.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    JsonStore.clearCache();
  });

  group('ProgramMemory Lifecycle', () {
    test('Accept -> generate -> apply -> clear (full flow)', () async {
      final repo = ProgramMemoryRepository();

      // Phase 1: User accepts replacement
      await repo.saveReplacementPreference('ex_legs_001', 'ex_legs_003');
      var memory = await repo.getMemory();
      expect(memory.replacementPreferences['ex_legs_001'], 'ex_legs_003');
      expect(memory.dismissedReplacementExerciseIds, isEmpty);

      // Phase 2: Generation happens (simulated by clearReplacements)
      await repo.clearReplacements();
      memory = await repo.getMemory();
      expect(memory.replacementPreferences, isEmpty,
          reason: 'Preferences should be cleared after generation');
      expect(memory.dismissedReplacementExerciseIds, isEmpty,
          reason: 'Dismissed exercises should be cleared after generation');
    });

    test('Dismiss -> survive one cycle -> clear on generation', () async {
      final repo = ProgramMemoryRepository();

      // Phase 1: User dismisses a replacement
      await repo.dismissReplacement('ex_legs_001');
      var memory = await repo.getMemory();
      expect(memory.dismissedReplacementExerciseIds, contains('ex_legs_001'));

      // Phase 2: After one program cycle (clearReplacements is called)
      await repo.clearReplacements();
      memory = await repo.getMemory();
      expect(memory.dismissedReplacementExerciseIds, isEmpty,
          reason: 'Dismissals should clear after one program cycle');
    });

    test('Multiple accept cycles work correctly', () async {
      final repo = ProgramMemoryRepository();

      // Cycle 1
      await repo.saveReplacementPreference('ex_legs_001', 'ex_legs_003');
      await repo.clearReplacements();

      var memory = await repo.getMemory();
      expect(memory.replacementPreferences, isEmpty);

      // Cycle 2
      await repo.saveReplacementPreference('ex_chest_001', 'ex_chest_003');
      memory = await repo.getMemory();
      expect(memory.replacementPreferences['ex_chest_001'], 'ex_chest_003');

      await repo.clearReplacements();
      memory = await repo.getMemory();
      expect(memory.replacementPreferences, isEmpty);
    });

    test('Dismiss then accept different exercise works', () async {
      final repo = ProgramMemoryRepository();

      await repo.dismissReplacement('ex_legs_001');
      await repo.saveReplacementPreference('ex_chest_001', 'ex_chest_003');

      final memory = await repo.getMemory();
      expect(memory.dismissedReplacementExerciseIds, contains('ex_legs_001'));
      expect(memory.replacementPreferences['ex_chest_001'], 'ex_chest_003');
    });

    test('Record completion does not affect dismissed state', () async {
      final repo = ProgramMemoryRepository();

      await repo.dismissReplacement('ex_legs_001');
      await repo.recordCompletion();

      final memory = await repo.getMemory();
      expect(memory.dismissedReplacementExerciseIds, contains('ex_legs_001'));
      expect(memory.lastCompletedAt, isNotNull);
    });

    test('Empty memory has clean defaults', () async {
      final repo = ProgramMemoryRepository();
      final memory = await repo.getMemory();

      expect(memory.lastCompletedAt, isNull);
      expect(memory.replacementPreferences, isEmpty);
      expect(memory.dismissedReplacementExerciseIds, isEmpty);
    });

    test('ToJson produces new field name', () {
      final memory = const ProgramMemory()
          .withDismissedReplacement('ex_test_001')
          .withReplacement('ex_from', 'ex_to');

      final json = memory.toJson();
      expect(json.containsKey('dismissedReplacementExerciseIds'), true);
      expect(json.containsKey('dismissedReplacementIds'), false);
      expect(json['dismissedReplacementExerciseIds'], ['ex_test_001']);
      expect(json['replacementPreferences'], {'ex_from': 'ex_to'});
    });
  });

  group('Memory State Transitions', () {
    test('State machine: empty -> replaced -> cleared', () {
      var memory = const ProgramMemory();

      expect(memory.replacementPreferences, isEmpty);
      expect(memory.dismissedReplacementExerciseIds, isEmpty);

      memory = memory.withReplacement('a', 'b');
      expect(memory.replacementPreferences['a'], 'b');

      memory = memory.clearReplacements();
      expect(memory.replacementPreferences, isEmpty);
      expect(memory.dismissedReplacementExerciseIds, isEmpty);
    });

    test('State machine: empty -> dismissed -> cleared', () {
      var memory = const ProgramMemory();

      memory = memory.withDismissedReplacement('x');
      expect(memory.dismissedReplacementExerciseIds, ['x']);

      memory = memory.clearReplacements();
      expect(memory.dismissedReplacementExerciseIds, isEmpty);
    });

    test('State machine: empty -> dismissed + replaced -> cleared all', () {
      var memory = const ProgramMemory();

      memory = memory
          .withDismissedReplacement('x')
          .withDismissedReplacement('y')
          .withReplacement('a', 'b');

      expect(memory.dismissedReplacementExerciseIds.length, 2);
      expect(memory.replacementPreferences.length, 1);

      memory = memory.clearReplacements();
      expect(memory.dismissedReplacementExerciseIds, isEmpty);
      expect(memory.replacementPreferences, isEmpty);
    });

    test('withCompletion preserves replacement state', () {
      var memory = const ProgramMemory()
          .withReplacement('a', 'b')
          .withDismissedReplacement('x');

      memory = memory.withCompletion(DateTime(2026, 6, 17));
      expect(memory.replacementPreferences['a'], 'b');
      expect(memory.dismissedReplacementExerciseIds, ['x']);
      expect(memory.lastCompletedAt, DateTime(2026, 6, 17));
    });
  });
}
