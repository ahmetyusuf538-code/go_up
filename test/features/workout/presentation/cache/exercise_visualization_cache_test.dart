import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/cache/exercise_visualization_cache.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer.dart';

class _TestRenderer implements ExerciseRenderer {
  final String label;
  const _TestRenderer(this.label);

  @override
  Widget build(BuildContext context, {double height = 220, ColorScheme? overrideColors}) {
    return Text(label);
  }
}

void main() {
  group('ExerciseVisualizationCache', () {
    test('returns null on cache miss', () {
      final cache = ExerciseVisualizationCache();
      expect(cache.get('ex_legs_001'), isNull);
    });

    test('returns renderer on cache hit', () {
      final cache = ExerciseVisualizationCache();
      final renderer = _TestRenderer('squat');
      cache.put('ex_legs_001', renderer);
      expect(cache.get('ex_legs_001'), same(renderer));
    });

    test('clear removes all entries', () {
      final cache = ExerciseVisualizationCache();
      cache.put('ex_legs_001', _TestRenderer('a'));
      cache.put('ex_chest_001', _TestRenderer('b'));
      cache.clear();
      expect(cache.get('ex_legs_001'), isNull);
      expect(cache.get('ex_chest_001'), isNull);
    });

    test('put replaces existing entry', () {
      final cache = ExerciseVisualizationCache();
      final oldR = _TestRenderer('old');
      final newR = _TestRenderer('new');
      cache.put('ex_legs_001', oldR);
      cache.put('ex_legs_001', newR);
      expect(cache.get('ex_legs_001'), same(newR));
    });
  });
}
