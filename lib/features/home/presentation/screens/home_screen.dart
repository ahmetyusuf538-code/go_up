import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/domain/enums.dart';
import '../../../../shared/widgets/app_scaffold_shell.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../program_generation/domain/models/program.dart';
import '../../../program_generation/presentation/viewmodels/program_notifier.dart';
import '../viewmodels/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final activeProgramAsync = ref.watch(activeProgramProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile card
          profileAsync.when(
            data: (profile) => profile != null
                ? _ProfileCard(profile: profile)
                : _MissingProfileCard(),
            loading: () => const SizedBox(height: 100,
                child: Center(child: CircularProgressIndicator())),
            error: (_, e) => _MissingProfileCard(),
          ),
          const SizedBox(height: 16),

          // Active program
          const Text('Aktif Program',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          activeProgramAsync.when(
            data: (program) {
              if (program == null) {
                return _EmptyProgramCard();
              }
              return _ActiveProgramCard(program: program);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _EmptyProgramCard(),
          ),
        ],
      ),
    );
  }
}

class _ActiveProgramCard extends ConsumerWidget {
  final Program program;
  const _ActiveProgramCard({required this.program});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compAsync = ref.watch(programCompletionProvider(program.id));

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => MainShell.switchTab(1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(program.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${program.daysPerWeek} gun / ${program.weeksDuration} hafta',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              compAsync.when(
                data: (comp) {
                  if (comp.planned == 0) {
                    return LinearProgressIndicator(
                      value: 0,
                      backgroundColor: Colors.grey.shade200,
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(
                        value: comp.ratio.clamp(0, 1),
                        backgroundColor: Colors.grey.shade200,
                      ),
                      const SizedBox(height: 4),
                      Text('${comp.completed}/${comp.planned} antrenman',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    ],
                  );
                },
                loading: () => LinearProgressIndicator(
                  value: 0,
                  backgroundColor: Colors.grey.shade200,
                ),
                error: (e, st) => LinearProgressIndicator(
                  value: 0,
                  backgroundColor: Colors.grey.shade200,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final UserProfile profile;
  const _ProfileCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                _ageLabel,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hos Geldiniz!',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(
                    '$_goalLabel  |  $_expLabel  |  $_locLabel',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${profile.daysPerWeek} gun / hafta  |  ${profile.sessionDuration} dk seans',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => context.push('/profile/edit'),
              tooltip: 'Profili Duzenle',
            ),
          ],
        ),
      ),
    );
  }

  String get _ageLabel {
    if (profile.age < 30) return profile.age.toString();
    return '${profile.age}';
  }

  String get _goalLabel => switch (profile.goal) {
    Goal.loseWeight => 'Kilo Verme', Goal.buildMuscle => 'Kas Gelistirme',
    Goal.gainStrength => 'Kuvvet', Goal.generalHealth => 'Genel Saglik',
    Goal.mobility => 'Mobilite', Goal.pelvicHealth => 'Pelvik Saglik',
  };

  String get _expLabel => switch (profile.experienceLevel) {
    ExperienceLevel.beginner => 'Baslangic', ExperienceLevel.intermediate => 'Orta',
    ExperienceLevel.advanced => 'Ileri',
  };

  String get _locLabel => profile.location == WorkoutLocation.home ? 'Ev' : 'Spor Salonu';
}

class _MissingProfileCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              child: Icon(Icons.person, size: 28),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profil Olusturulmadi',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  Text('Program olusturmak icin gerekli',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => context.push('/profile/edit'),
              child: const Text('Olustur'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyProgramCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.fitness_center, size: 48,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            const Text('Henuz bir programiniz yok',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => MainShell.switchTab(1),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Program Olustur'),
            ),
          ],
        ),
      ),
    );
  }
}
