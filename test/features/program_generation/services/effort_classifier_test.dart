import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/program_generation/domain/services/effort_classifier.dart';

void main() {
  final classifier = EffortClassifier();

  group('EffortClassifier.classify', () {
    test('squat is high effort (compound, priority 1, pattern load 4)', () {
      final result = classifier.classify(
        isCompound: true, priority: 1,
        movementPattern: 'squat', category: 'legs',
      );
      expect(result, EffortLevel.high);
    });

    test('push-up is high effort (compound, priority 2, pattern load 3)', () {
      final result = classifier.classify(
        isCompound: true, priority: 2,
        movementPattern: 'push', category: 'chest',
      );
      expect(result, EffortLevel.high);
    });

    test('bicep curl is medium effort (isolation, priority 3, pattern load 3)', () {
      final result = classifier.classify(
        isCompound: false, priority: 3,
        movementPattern: 'pull', category: 'arms',
      );
      expect(result, EffortLevel.medium);
    });

    test('arm circle is low effort (mobility, always low)', () {
      final result = classifier.classify(
        isCompound: false, priority: 3,
        movementPattern: 'mobility', category: 'mobility',
      );
      expect(result, EffortLevel.low);
    });

    test('pelvic floor is low effort (override)', () {
      final result = classifier.classify(
        isCompound: false, priority: 3,
        movementPattern: 'core', category: 'pelvicFloor',
      );
      expect(result, EffortLevel.low);
    });
  });

  group('set distribution', () {
    test('low → 1 set', () => expect(EffortLevel.low.sets, 1));
    test('medium → 1 set', () => expect(EffortLevel.medium.sets, 1));
    test('high → 2 sets', () => expect(EffortLevel.high.sets, 2));
  });
}
