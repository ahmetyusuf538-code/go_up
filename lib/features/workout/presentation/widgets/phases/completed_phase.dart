import 'package:flutter/material.dart';
import '../exercise_visual_widget.dart';

class CompletedPhase extends StatelessWidget {
  final String completedExerciseName;
  final String? nextExerciseName;
  final String? nextExerciseId;
  final int currentIndex;
  final int totalExercises;
  final VoidCallback onNext;

  const CompletedPhase({
    super.key,
    required this.completedExerciseName,
    this.nextExerciseName,
    this.nextExerciseId,
    required this.currentIndex,
    required this.totalExercises,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            const Text(
              'Tamamlandi!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              completedExerciseName,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withAlpha(130),
              ),
            ),
            if (nextExerciseName != null && nextExerciseId != null) ...[
              const SizedBox(height: 32),
              Text(
                'Sonraki',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withAlpha(100),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 280,
                child: ExerciseVisualWidget(
                  exerciseName: nextExerciseName!,
                  exerciseId: nextExerciseId!,
                  height: 150,
                ),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Sonrakine Gec',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
