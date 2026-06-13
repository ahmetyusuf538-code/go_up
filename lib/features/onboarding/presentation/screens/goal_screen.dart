import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);
    final data = notifier.data;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Hedefiniz', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Goal.values.map((goal) {
              return ChoiceChip(
                label: Text(_goalLabel(goal)),
                selected: data.goal == goal,
                onSelected: (selected) {
                  if (selected) notifier.updateGoal(goal);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _goalLabel(Goal goal) {
    switch (goal) {
      case Goal.loseWeight: return 'Kilo verme';
      case Goal.buildMuscle: return 'Kas gelistirme';
      case Goal.gainStrength: return 'Kuvvet';
      case Goal.generalHealth: return 'Genel saglik';
      case Goal.mobility: return 'Mobilite';
      case Goal.pelvicHealth: return 'Pelvik taban';
    }
  }
}
