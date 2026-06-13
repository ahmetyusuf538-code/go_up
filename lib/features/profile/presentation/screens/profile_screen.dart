import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/domain/enums.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../home/presentation/viewmodels/home_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilim'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/profile/edit'),
            tooltip: 'Profili Duzenle',
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Profil bulunamadi',
                      style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/onboarding'),
                    child: const Text('Profil Olustur'),
                  ),
                ],
              ),
            );
          }
          return _ProfileContent(profile: profile);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final UserProfile profile;
  const _ProfileContent({required this.profile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      profile.age.toString(),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_goalLabel(profile.goal),
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          '${_expLabel(profile.experienceLevel)} | ${_locLabel(profile.location)}',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Body metrics
          _Section(title: 'Vucut Olculeri', children: [
            _RowItem(icon: Icons.cake, label: 'Yas', value: '${profile.age}'),
            _RowItem(icon: Icons.straighten, label: 'Boy', value: profile.height != null ? '${profile.height} cm' : 'Belirtilmedi'),
            _RowItem(icon: Icons.monitor_weight, label: 'Kilo', value: profile.weight != null ? '${profile.weight} kg' : 'Belirtilmedi'),
            _RowItem(icon: Icons.wc, label: 'Cinsiyet', value: profile.gender == Gender.male ? 'Erkek' : 'Kadin'),
          ]),

          // Training preferences
          _Section(title: 'Antrenman Tercihleri', children: [
            _RowItem(icon: Icons.fitness_center, label: 'Hedef', value: _goalLabel(profile.goal)),
            _RowItem(icon: Icons.trending_up, label: 'Seviye', value: _expLabel(profile.experienceLevel)),
            _RowItem(icon: Icons.home, label: 'Ortam', value: _locLabel(profile.location)),
            _RowItem(icon: Icons.directions_run, label: 'Aktivite', value: _actLabel(profile.activityLevel)),
            _RowItem(icon: Icons.calendar_today, label: 'Gun / Hafta', value: '${profile.daysPerWeek} gun'),
            _RowItem(icon: Icons.timer, label: 'Seans Suresi', value: '${profile.sessionDuration} dk'),
          ]),

          // Pain regions
          if (profile.painRegions.isNotEmpty) ...[
            const SizedBox(height: 16),
            _Section(title: 'Saglik Durumu', children: [
              _RowItem(
                icon: Icons.healing,
                label: 'Agrili Bolgeler',
                value: profile.painRegions.map(_partLabel).join(', '),
              ),
            ]),
          ],
        ],
      ),
    );
  }

  String _goalLabel(Goal g) => switch (g) {
    Goal.loseWeight => 'Kilo Verme', Goal.buildMuscle => 'Kas Gelistirme',
    Goal.gainStrength => 'Kuvvet', Goal.generalHealth => 'Genel Saglik',
    Goal.mobility => 'Mobilite', Goal.pelvicHealth => 'Pelvik Saglik',
  };
  String _expLabel(ExperienceLevel e) => switch (e) {
    ExperienceLevel.beginner => 'Baslangic', ExperienceLevel.intermediate => 'Orta',
    ExperienceLevel.advanced => 'Ileri',
  };
  String _locLabel(WorkoutLocation l) => l == WorkoutLocation.home ? 'Ev' : 'Spor Salonu';
  String _actLabel(ActivityLevel a) => switch (a) {
    ActivityLevel.sedentary => 'Hareketsiz', ActivityLevel.lightlyActive => 'Az Aktif',
    ActivityLevel.moderatelyActive => 'Orta Aktif', ActivityLevel.veryActive => 'Cok Aktif',
  };
  String _partLabel(BodyPart p) => switch (p) {
    BodyPart.neck => 'Boyun', BodyPart.shoulder => 'Omuz', BodyPart.elbow => 'Dirsek',
    BodyPart.wrist => 'Bilek', BodyPart.lowerBack => 'Bel', BodyPart.hip => 'Kalca',
    BodyPart.knee => 'Diz', BodyPart.ankle => 'Ayak Bilegi',
  };
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _RowItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          SizedBox(width: 100, child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 14))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
        ],
      ),
    );
  }
}
