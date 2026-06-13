import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class WorkoutPreferencesScreen extends ConsumerWidget {
  const WorkoutPreferencesScreen({super.key});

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
          const Text('Antrenman Yeri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: WorkoutLocation.values.map((loc) {
              return ChoiceChip(
                label: Text(loc == WorkoutLocation.home ? 'Ev' : 'Spor Salonu'),
                selected: data.location == loc,
                onSelected: (selected) {
                  if (selected) notifier.updateLocation(loc);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('Haftalik Gun Sayisi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [2, 3, 4, 5, 6].map((days) {
              return ChoiceChip(
                label: Text('$days'),
                selected: data.daysPerWeek == days,
                onSelected: (selected) {
                  if (selected) notifier.updateDaysPerWeek(days);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('Seans Suresi (dakika)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [20, 30, 45, 60, 90].map((duration) {
              return ChoiceChip(
                label: Text('$duration dk'),
                selected: data.sessionDuration == duration,
                onSelected: (selected) {
                  if (selected) notifier.updateSessionDuration(duration);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
