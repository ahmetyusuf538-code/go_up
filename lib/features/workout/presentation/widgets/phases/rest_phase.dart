import 'package:flutter/material.dart';

class RestPhase extends StatelessWidget {
  final int countdown;
  final int currentSet;
  final int totalSets;
  final VoidCallback onSkip;

  const RestPhase({
    super.key,
    required this.countdown,
    required this.currentSet,
    required this.totalSets,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${countdown}s',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w700,
              color: Colors.white.withAlpha(150),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Dinlenme',
            style: TextStyle(fontSize: 18, color: Colors.white38),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(25),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Sonraki: Set $currentSet/$totalSets',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withAlpha(150),
              ),
            ),
          ),
          const SizedBox(height: 24),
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
