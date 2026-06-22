import '../models/exercise_visualization_config.dart';

class ExerciseRendererResolver {
  static const _webpAssetBase = 'assets/exercises/webp';

  Future<bool> hasAsset(String exerciseId) async {
    return false;
  }

  Future<ExerciseVisualizationConfig> resolve(
    String exerciseId,
    String exerciseName,
  ) async {
    if (await hasAsset(exerciseId)) {
      return ExerciseVisualizationConfig(
        type: RendererType.webp,
        assetPath: '$_webpAssetBase/$exerciseId/${exerciseId}_front.webp',
        exerciseId: exerciseId,
        exerciseName: exerciseName,
      );
    }

    return ExerciseVisualizationConfig(
      type: RendererType.skeleton,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
    );
  }
}
