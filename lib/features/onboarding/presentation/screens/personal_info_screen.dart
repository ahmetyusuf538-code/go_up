import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class PersonalInfoScreen extends ConsumerWidget {
  const PersonalInfoScreen({super.key});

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
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Yas'),
            onChanged: (value) {
              final age = int.tryParse(value);
              if (age != null) notifier.updateAge(age);
            },
          ),
          const SizedBox(height: 16),
          const Text('Cinsiyet'),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Erkek'),
                selected: data.gender == Gender.male,
                onSelected: (selected) {
                  if (selected) notifier.updateGender(Gender.male);
                },
              ),
              ChoiceChip(
                label: const Text('Kadin'),
                selected: data.gender == Gender.female,
                onSelected: (selected) {
                  if (selected) notifier.updateGender(Gender.female);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Boy (cm) - Opsiyonel'),
            onChanged: (value) {
              final height = double.tryParse(value);
              notifier.updateHeight(height);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Kilo (kg) - Opsiyonel'),
            onChanged: (value) {
              final weight = double.tryParse(value);
              notifier.updateWeight(weight);
            },
          ),
        ],
      ),
    );
  }
}
