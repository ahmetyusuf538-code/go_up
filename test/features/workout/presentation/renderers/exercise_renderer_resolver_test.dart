import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer_resolver.dart';
import 'package:go_up/features/workout/presentation/models/exercise_visualization_config.dart';

void main() {
  group('ExerciseRendererResolver.resolve', () {
    final resolver = ExerciseRendererResolver();

    test('returns skeleton config for known exercise', () async {
      final config = await resolver.resolve('ex_legs_001', 'Squat');
      expect(config.type, RendererType.skeleton);
      expect(config.exerciseId, 'ex_legs_001');
      expect(config.exerciseName, 'Squat');
    });

    test('supportsDualPanel is true for skeleton', () async {
      final config = await resolver.resolve('ex_chest_001', 'Push Up');
      expect(config.supportsDualPanel, isTrue);
    });

    test('returns skeleton config for unknown exercise', () async {
      final config = await resolver.resolve('ex_nonexistent', 'Unknown');
      expect(config.type, RendererType.skeleton);
    });
  });

  group('ExerciseRendererResolver.hasAsset', () {
    final resolver = ExerciseRendererResolver();

    test('returns false for all exercise IDs', () async {
      expect(await resolver.hasAsset('ex_legs_001'), isFalse);
      expect(await resolver.hasAsset('ex_chest_001'), isFalse);
      expect(await resolver.hasAsset('ex_nonexistent'), isFalse);
    });
  });
}
