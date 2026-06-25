import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/workout/presentation/renderers/png_renderer.dart';
import 'package:go_up/features/workout/presentation/renderers/exercise_renderer.dart';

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
  group('PngRenderer', () {
    const pngPath = 'assets/exercises/images/ex_legs_001.png';

    testWidgets('builds without error with valid asset', (tester) async {
      final testBundle = _TestAssetBundle({
        pngPath: [137, 80, 78, 71, 13, 10, 26, 10], // Minimal PNG header
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DefaultAssetBundle(
              bundle: testBundle,
              child: Builder(
                builder: (context) {
                  final renderer = const PngRenderer(
                    assetPath: pngPath,
                    exerciseId: 'ex_legs_001',
                    exerciseName: 'Squat',
                  );
                  return renderer.build(context);
                },
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('shows fallback icon when asset load fails', (tester) async {
      final emptyBundle = _TestAssetBundle({});

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DefaultAssetBundle(
              bundle: emptyBundle,
              child: Builder(
                builder: (context) {
                  final renderer = const PngRenderer(
                    assetPath: 'assets/exercises/images/nonexistent.png',
                    exerciseId: 'ex_nonexistent',
                    exerciseName: 'Unknown',
                  );
                  return renderer.build(context);
                },
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byIcon(Icons.image_not_supported), findsOneWidget);
    });

    test('implements ExerciseRenderer interface', () {
      const renderer = PngRenderer(
        assetPath: pngPath,
        exerciseId: 'ex_legs_001',
        exerciseName: 'Squat',
      );
      expect(renderer, isA<ExerciseRenderer>());
    });

    test('stores assetPath, exerciseId, and exerciseName', () {
      const renderer = PngRenderer(
        assetPath: pngPath,
        exerciseId: 'ex_legs_001',
        exerciseName: 'Squat',
      );
      expect(renderer.assetPath, pngPath);
      expect(renderer.exerciseId, 'ex_legs_001');
      expect(renderer.exerciseName, 'Squat');
    });
  });
}
