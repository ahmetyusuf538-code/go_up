import 'package:flutter/material.dart';

class PreparationPhase extends StatelessWidget {
  final int countdown;
  final String exerciseName;
  final int currentIndex;
  final int totalExercises;
  final VoidCallback onSkip;

  const PreparationPhase({
    super.key,
    required this.countdown,
    required this.exerciseName,
    required this.currentIndex,
    required this.totalExercises,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withAlpha(80), width: 3),
              color: Colors.white.withAlpha(13),
            ),
            child: Center(
              child: Text(
                '$countdown',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            exerciseName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hazirlan...',
            style: TextStyle(fontSize: 16, color: Colors.white.withAlpha(130)),
          ),
          const SizedBox(height: 32),
          TextButton(
            onPressed: onSkip,
            child: Text(
              'Atla',
              style: TextStyle(color: Colors.white.withAlpha(100)),
            ),
          ),
        ],
      ),
    );
  }
}
