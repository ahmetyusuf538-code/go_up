import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../../exercise_library/data/sources/exercise_image_service.dart';

class ExerciseAnimationWidget extends StatelessWidget {
  final String exerciseId;
  final double height;

  const ExerciseAnimationWidget({
    super.key,
    required this.exerciseId,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    final animationUrl = ExerciseImageService.animation(exerciseId);
    final images = ExerciseImageService.images(exerciseId);

    if (animationUrl != null) {
      return SizedBox(
        height: height,
        child: Lottie.network(
          animationUrl,
          fit: BoxFit.contain,
          repeat: true,
          errorBuilder: (_, _, _) => _buildGifFallback(images),
        ),
      );
    }

    if (images.isNotEmpty) {
      return _buildGifFallback(images);
    }

    return const SizedBox.shrink();
  }

  Widget _buildGifFallback(List<String> imageUrls) {
    return SizedBox(
      height: height,
      child: Image.network(
        imageUrls.first,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        },
      ),
    );
  }
}
