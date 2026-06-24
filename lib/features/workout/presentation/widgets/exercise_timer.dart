import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExerciseTimer extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final bool isPaused;
  final bool isCompleted;
  final VoidCallback onTogglePause;

  const ExerciseTimer({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    this.isPaused = false,
    this.isCompleted = false,
    required this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = isCompleted || totalSeconds == 0
        ? 1.0
        : remainingSeconds / totalSeconds;

    Color color;
    if (isCompleted) {
      color = const Color(0xFF1D9E75);
    } else if (isPaused) {
      color = theme.colorScheme.primary.withAlpha(150);
    } else {
      color = theme.colorScheme.primary;
    }

    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTogglePause();
      },
      child: SizedBox(
        width: 140,
        height: 140,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 10,
                color: color,
                backgroundColor: color.withAlpha(40),
              ),
            ),
            if (isCompleted)
              const Icon(Icons.check, size: 48, color: Color(0xFF1D9E75))
            else if (isPaused)
              const Icon(Icons.play_arrow_rounded, size: 48, color: Colors.white)
            else
              Text(
                '$minutes:$seconds',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
