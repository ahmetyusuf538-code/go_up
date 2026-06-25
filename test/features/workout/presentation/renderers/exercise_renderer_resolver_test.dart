import 'dart:io' as io;
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer_resolver.dart';
import 'package:go_up/features/workout/presentation/models/exercise_visualization_config.dart';

class _TestAssetBundle extends CachingAssetBundle {
  _TestAssetBundle(this._assets);

  final Map<String, List<int>> _assets;

  @override
  Future<ByteData> load(String key) async {
    if (_assets.containsKey(key)) {
      final bytes = Uint8List.fromList(_assets[key]!);
      return bytes.buffer.asByteData();
    }
    throw Exception('Unable to load asset: $key');
  }
}

void main() {
  late List<int> exLegs001PngBytes;
  late _TestAssetBundle assetBundle;
  late _TestAssetBundle emptyBundle;

  setUpAll(() async {
    final file = io.File('assets/exercises/images/ex_legs_001.png');
    exLegs001PngBytes = await file.readAsBytes();
  });

  setUp(() {
    assetBundle = _TestAssetBundle({
      'assets/exercises/images/ex_legs_001.png': exLegs001PngBytes,
    });
    emptyBundle = _TestAssetBundle({});
  });

  group('ExerciseRendererResolver.resolve', () {
    test('returns png config for ex_legs_001 (has asset)', () async {
      final resolver = ExerciseRendererResolver(bundle: assetBundle);
      final config = await resolver.resolve('ex_legs_001', 'Squat');
      expect(config.type, RendererType.png);
      expect(config.assetPath, 'assets/exercises/images/ex_legs_001.png');
      expect(config.exerciseId, 'ex_legs_001');
      expect(config.exerciseName, 'Squat');
    });

    test('returns skeleton config for exercise without PNG asset', () async {
      final resolver = ExerciseRendererResolver(bundle: emptyBundle);
      final config = await resolver.resolve('ex_chest_001', 'Push Up');
      expect(config.type, RendererType.skeleton);
      expect(config.supportsDualPanel, isTrue);
    });

    test('returns skeleton config for unknown exercise', () async {
      final resolver = ExerciseRendererResolver();
      final config = await resolver.resolve('ex_nonexistent', 'Unknown');
      expect(config.type, RendererType.skeleton);
    });
  });

  group('ExerciseRendererResolver.hasAsset', () {
    test('returns true for ex_legs_001 (asset exists)', () async {
      final resolver = ExerciseRendererResolver(bundle: assetBundle);
      expect(await resolver.hasAsset('ex_legs_001'), isTrue);
    });

    test('returns false for exercise ID without asset', () async {
      final resolver = ExerciseRendererResolver(bundle: emptyBundle);
      expect(await resolver.hasAsset('ex_chest_001'), isFalse);
      expect(await resolver.hasAsset('ex_nonexistent'), isFalse);
    });
  });
}
