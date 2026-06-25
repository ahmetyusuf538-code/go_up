import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/exercise_visualization_config.dart';

class ExerciseRendererResolver {
  static const _pngAssetBase = 'assets/exercises/images';

  final AssetBundle _bundle;

  ExerciseRendererResolver({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  Future<bool> hasAsset(String exerciseId) async {
    try {
      await _bundle.load('$_pngAssetBase/$exerciseId.png');
      return true;
    } catch (_) {
      return false;
    }
  }

  String _pngAssetPath(String exerciseId) =>
      '$_pngAssetBase/$exerciseId.png';

  Future<ExerciseVisualizationConfig> resolve(
    String exerciseId,
    String exerciseName,
  ) async {
    if (await hasAsset(exerciseId)) {
      return ExerciseVisualizationConfig(
        type: RendererType.png,
        assetPath: _pngAssetPath(exerciseId),
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        supportsDualPanel: false,
      );
    }

    return ExerciseVisualizationConfig(
      type: RendererType.skeleton,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
    );
  }
}
