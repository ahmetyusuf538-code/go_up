import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/domain/enums.dart';
import '../viewmodels/onboarding_notifier.dart';

class PersonalInfoScreen extends ConsumerStatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  ConsumerState<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends ConsumerState<PersonalInfoScreen> {
  late final TextEditingController _ageCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;

  @override
  void initState() {
    super.initState();
    final data = ref.read(onboardingNotifierProvider.notifier).data;
    _ageCtrl = TextEditingController(text: data.age > 0 ? data.age.toString() : '');
    _heightCtrl = TextEditingController(text: data.height?.toString() ?? '');
    _weightCtrl = TextEditingController(text: data.weight?.toString() ?? '');
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(onboardingNotifierProvider);
    final notifier = ref.read(onboardingNotifierProvider.notifier);
    final data = notifier.data;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          TextField(
            controller: _ageCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Yas', border: OutlineInputBorder()),
            onChanged: (value) {
              final age = int.tryParse(value);
              if (age != null) notifier.updateAge(age);
            },
          ),
          const SizedBox(height: 16),
          const Text('Cinsiyet', style: TextStyle(fontWeight: FontWeight.w600)),
          Wrap(spacing: 8, children: [
            ChoiceChip(
              label: const Text('Erkek'), selected: data.gender == Gender.male,
              onSelected: (_) => notifier.updateGender(Gender.male),
            ),
            ChoiceChip(
              label: const Text('Kadin'), selected: data.gender == Gender.female,
              onSelected: (_) => notifier.updateGender(Gender.female),
            ),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: _heightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Boy (cm) - Opsiyonel', border: OutlineInputBorder()),
            onChanged: (v) => notifier.updateHeight(double.tryParse(v)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _weightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Kilo (kg) - Opsiyonel', border: OutlineInputBorder()),
            onChanged: (v) => notifier.updateWeight(double.tryParse(v)),
          ),
        ],
      ),
    );
  }
}
