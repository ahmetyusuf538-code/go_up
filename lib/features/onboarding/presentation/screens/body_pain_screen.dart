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
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFAEEDA),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Text('⚠️', style: TextStyle(fontSize: 18)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ağrılı bölgelerini seç — o bölgelere yük bindirecek egzersizleri programdan çıkaracağım.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF633806)),
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: BodyPart.values.map((part) {
            final hasPain = data.painRegions[part] ?? false;
            return GestureDetector(
              onTap: () => notifier.updatePainRegion(part, !hasPain),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: hasPain
                      ? const Color(0xFFFCEBEB)
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: hasPain
                        ? const Color(0xFFE24B4A)
                        : colorScheme.outlineVariant,
                    width: hasPain ? 1.5 : 0.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasPain) ...[
                      const Icon(Icons.warning_amber_rounded,
                          color: Color(0xFFA32D2D), size: 16),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      _label(part),
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: hasPain
                            ? const Color(0xFFA32D2D)
                            : colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (!BodyPart.values.any((p) => data.painRegions[p] ?? false))
          const Center(
            child: Text(
              'Ağrın yoksa devam et — harika!',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF1D9E75),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  String _label(BodyPart p) => switch (p) {
        BodyPart.neck => 'Boyun',
        BodyPart.shoulder => 'Omuz',
        BodyPart.elbow => 'Dirsek',
        BodyPart.wrist => 'Bilek',
        BodyPart.lowerBack => 'Bel',
        BodyPart.hip => 'Kalça',
        BodyPart.knee => 'Diz',
        BodyPart.ankle => 'Ayak bileği',
      };
}
