import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/domain/enums.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../home/presentation/viewmodels/home_providers.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _daysCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();

  Gender _gender = Gender.male;
  Goal _goal = Goal.generalHealth;
  ExperienceLevel _experience = ExperienceLevel.beginner;
  ActivityLevel _activity = ActivityLevel.sedentary;
  WorkoutLocation _location = WorkoutLocation.home;
  int _daysPerWeek = 3;
  int _sessionDuration = 30;
  final Map<BodyPart, bool> _painRegions = {for (var p in BodyPart.values) p: false};
  bool _loading = false;
  bool _loaded = false;

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _daysCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  void _loadProfile(UserProfile p) {
    if (_loaded) return;
    _loaded = true;
    _ageCtrl.text = p.age.toString();
    if (p.height != null) _heightCtrl.text = p.height.toString();
    if (p.weight != null) _weightCtrl.text = p.weight.toString();
    _gender = p.gender;
    _goal = p.goal;
    _experience = p.experienceLevel;
    _activity = p.activityLevel;
    _location = p.location;
    _daysPerWeek = p.daysPerWeek;
    _sessionDuration = p.sessionDuration;
    _daysCtrl.text = _daysPerWeek.toString();
    _durationCtrl.text = _sessionDuration.toString();
    for (final part in p.painRegions) {
      _painRegions[part] = true;
    }
    setState(() {});
  }

  Future<void> _save() async {
    final age = int.tryParse(_ageCtrl.text) ?? _profile!.age;
    final height = double.tryParse(_heightCtrl.text);
    final weight = double.tryParse(_weightCtrl.text);
    final days = int.tryParse(_daysCtrl.text) ?? _daysPerWeek;
    final duration = int.tryParse(_durationCtrl.text) ?? _sessionDuration;

    setState(() => _loading = true);
    try {
      final repo = UserProfileRepositoryImpl();
      await repo.saveUserProfile(UserProfile(
        age: age,
        gender: _gender,
        height: height,
        weight: weight,
        activityLevel: _activity,
        experienceLevel: _experience,
        goal: _goal,
        location: _location,
        daysPerWeek: days,
        sessionDuration: duration,
        painRegions: _painRegions.entries.where((e) => e.value).map((e) => e.key).toList(),
      ));
      if (mounted) {
        ref.invalidate(userProfileProvider);
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil guncellendi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  UserProfile? get _profile {
    final async = ref.read(userProfileProvider);
    return async.valueOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profili Duzenle'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _save,
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Kaydet'),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Profil bulunamadi'));
          }
          _loadProfile(profile);
          return _buildForm(context);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(controller: _ageCtrl, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Yas', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        const Text('Cinsiyet', style: TextStyle(fontWeight: FontWeight.w600)),
        Row(children: [
          Expanded(child: ChoiceChip(label: const Text('Erkek'), selected: _gender == Gender.male,
            onSelected: (_) => setState(() => _gender = Gender.male))),
          const SizedBox(width: 8),
          Expanded(child: ChoiceChip(label: const Text('Kadin'), selected: _gender == Gender.female,
            onSelected: (_) => setState(() => _gender = Gender.female))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextField(controller: _heightCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Boy (cm)', border: OutlineInputBorder()))),
          const SizedBox(width: 12),
          Expanded(child: TextField(controller: _weightCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Kilo (kg)', border: OutlineInputBorder()))),
        ]),
        const SizedBox(height: 20),
        const Text('Hedef', style: TextStyle(fontWeight: FontWeight.w600)),
        Wrap(spacing: 8, children: Goal.values.map((g) => ChoiceChip(
          label: Text(_gLabel(g)), selected: _goal == g,
          onSelected: (_) => setState(() => _goal = g),
        )).toList()),
        const SizedBox(height: 16),
        const Text('Deneyim', style: TextStyle(fontWeight: FontWeight.w600)),
        Wrap(spacing: 8, children: ExperienceLevel.values.map((e) => ChoiceChip(
          label: Text(_eLabel(e)), selected: _experience == e,
          onSelected: (_) => setState(() => _experience = e),
        )).toList()),
        const SizedBox(height: 16),
        const Text('Ortam', style: TextStyle(fontWeight: FontWeight.w600)),
        Wrap(spacing: 8, children: WorkoutLocation.values.map((l) => ChoiceChip(
          label: Text(l == WorkoutLocation.home ? 'Ev' : 'Spor Salonu'), selected: _location == l,
          onSelected: (_) => setState(() => _location = l),
        )).toList()),
        const SizedBox(height: 16),
        const Text('Aktivite Seviyesi', style: TextStyle(fontWeight: FontWeight.w600)),
        Wrap(spacing: 8, children: ActivityLevel.values.map((a) => ChoiceChip(
          label: Text(_aLabel(a)), selected: _activity == a,
          onSelected: (_) => setState(() => _activity = a),
        )).toList()),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: TextField(controller: _daysCtrl, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Gun / Hafta', border: OutlineInputBorder()))),
          const SizedBox(width: 12),
          Expanded(child: TextField(controller: _durationCtrl, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Sure (dk)', border: OutlineInputBorder()))),
        ]),
        const SizedBox(height: 20),
        const Text('Agrili Bolgeler', style: TextStyle(fontWeight: FontWeight.w600)),
        Wrap(spacing: 8, children: BodyPart.values.map((p) => FilterChip(
          label: Text(_pLabel(p)), selected: _painRegions[p] ?? false,
          onSelected: (v) => setState(() => _painRegions[p] = v),
        )).toList()),
        const SizedBox(height: 40),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _loading ? null : _save,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: const Text('Kaydet', style: TextStyle(fontSize: 16)),
        )),
      ],
    );
  }

  String _gLabel(Goal g) => switch (g) { Goal.loseWeight => 'Kilo Verme', Goal.buildMuscle => 'Kas', Goal.gainStrength => 'Kuvvet', Goal.generalHealth => 'Saglik', Goal.mobility => 'Mobilite', Goal.pelvicHealth => 'Pelvik' };
  String _eLabel(ExperienceLevel e) => switch (e) { ExperienceLevel.beginner => 'Baslangic', ExperienceLevel.intermediate => 'Orta', ExperienceLevel.advanced => 'Ileri' };
  String _aLabel(ActivityLevel a) => switch (a) { ActivityLevel.sedentary => 'Hareketsiz', ActivityLevel.lightlyActive => 'Az Aktif', ActivityLevel.moderatelyActive => 'Orta', ActivityLevel.veryActive => 'Cok Aktif' };
  String _pLabel(BodyPart p) => switch (p) { BodyPart.neck => 'Boyun', BodyPart.shoulder => 'Omuz', BodyPart.elbow => 'Dirsek', BodyPart.wrist => 'Bilek', BodyPart.lowerBack => 'Bel', BodyPart.hip => 'Kalca', BodyPart.knee => 'Diz', BodyPart.ankle => 'Ayak Bilegi' };
}
