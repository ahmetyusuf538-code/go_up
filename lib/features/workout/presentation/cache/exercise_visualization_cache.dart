import '../renderers/exercise_renderer.dart';

class ExerciseVisualizationCache {
  final Map<String, ExerciseRenderer> _renderers = {};

  ExerciseRenderer? get(String exerciseId) => _renderers[exerciseId];

  void put(String exerciseId, ExerciseRenderer renderer) {
    _renderers[exerciseId] = renderer;
  }

  void clear() {
    _renderers.clear();
  }
}
