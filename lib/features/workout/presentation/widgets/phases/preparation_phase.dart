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
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primaryContainer,
            ),
            alignment: Alignment.center,
            child: Text(
              '$countdown',
              style: TextStyle(
                fontSize: 52,
                fontWeight: FontWeight.w800,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            exerciseName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hazirlan...',
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurface.withAlpha(150),
            ),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: onSkip,
            child: Text(
              'Atla',
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
