import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class BodyPainScreen extends ConsumerWidget {
  const BodyPainScreen({super.key});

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
          const Text(
            'Agrili Bolgeler (Secili = Agrili)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: BodyPart.values.map((part) {
              return FilterChip(
                label: Text(_bodyPartLabel(part)),
                selected: data.painRegions[part] ?? false,
                onSelected: (selected) {
                  notifier.updatePainRegion(part, selected);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _bodyPartLabel(BodyPart part) {
    switch (part) {
      case BodyPart.neck: return 'Boyun';
      case BodyPart.shoulder: return 'Omuz';
      case BodyPart.elbow: return 'Dirsek';
      case BodyPart.wrist: return 'Bilek';
      case BodyPart.lowerBack: return 'Bel';
      case BodyPart.hip: return 'Kalca';
      case BodyPart.knee: return 'Diz';
      case BodyPart.ankle: return 'Ayak bilegi';
    }
  }
}
