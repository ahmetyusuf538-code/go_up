import 'package:flutter/material.dart';
import '../../../../core/domain/enums.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../program_generation/data/services/program_generation_service_impl.dart';
import '../../../program_generation/domain/models/program.dart';
import '../../../program_generation/domain/models/program_day.dart';
import '../../../program_generation/domain/services/rules/experience_rules.dart';
import '../../../program_generation/domain/services/rules/goal_rules.dart';
import '../../../program_generation/domain/services/rules/duration_rules.dart';

class ProgramDebugScreen extends StatefulWidget {
  const ProgramDebugScreen({super.key});

  @override
  State<ProgramDebugScreen> createState() => _ProgramDebugScreenState();
}

class _ProgramDebugScreenState extends State<ProgramDebugScreen> {
  final _results = <_ProfileResult>[];
  bool _loading = true;
  String? _error;

  static const _profiles = [
    (
      label: 'Beginner - Kilo Verme - Ev - 3 gun - 20 dk',
      profile: UserProfile(
        age: 30,
        gender: Gender.male,
        height: 175,
        weight: 85,
        activityLevel: ActivityLevel.sedentary,
        experienceLevel: ExperienceLevel.beginner,
        goal: Goal.loseWeight,
        location: WorkoutLocation.home,
        daysPerWeek: 3,
        sessionDuration: 20,
        painRegions: [],
      ),
    ),
    (
      label: 'Intermediate - Kas Gelistirme - Salon - 4 gun - 45 dk',
      profile: UserProfile(
        age: 25,
        gender: Gender.male,
        height: 180,
        weight: 78,
        activityLevel: ActivityLevel.moderatelyActive,
        experienceLevel: ExperienceLevel.intermediate,
        goal: Goal.buildMuscle,
        location: WorkoutLocation.gym,
        daysPerWeek: 4,
        sessionDuration: 45,
        painRegions: [],
      ),
    ),
    (
      label: 'Advanced - Kuvvet - Salon - 6 gun - 60 dk',
      profile: UserProfile(
        age: 28,
        gender: Gender.male,
        height: 178,
        weight: 82,
        activityLevel: ActivityLevel.veryActive,
        experienceLevel: ExperienceLevel.advanced,
        goal: Goal.gainStrength,
        location: WorkoutLocation.gym,
        daysPerWeek: 6,
        sessionDuration: 60,
        painRegions: [],
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _generateAll();
  }

  Future<void> _generateAll() async {
    try {
      final exerciseRepo = ExerciseRepositoryImpl();
      await exerciseRepo.seedExercisesIfNeeded();
      final allExercises = await exerciseRepo.getAllExercises();

      final service = ProgramGenerationServiceImpl();
      final results = <_ProfileResult>[];

      for (final p in _profiles) {
        try {
          final program =
              await service.generate(p.profile, allExercises);
          results.add(_ProfileResult(
            label: p.label,
            profile: p.profile,
            program: program,
          ));
        } catch (e) {
          results.add(_ProfileResult(
            label: p.label,
            profile: p.profile,
            program: null,
            error: e.toString(),
          ));
        }
      }

      setState(() {
        _results.addAll(results);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Program Motoru Dogrulama')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _results.length,
                  itemBuilder: (context, index) =>
                      _buildProfileResult(_results[index], theme),
                ),
    );
  }

  Widget _buildProfileResult(_ProfileResult result, ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(result.label,
                  style:
                      theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),

            if (result.error != null) ...[
              _ErrorBox(result.error!),
            ] else if (result.program != null) ...[
              _buildProgramSummary(result, theme),
              const Divider(height: 24),
              _buildRules(result.profile, theme),
              const Divider(height: 24),
              _buildDayList(result.program!, theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProgramSummary(_ProfileResult result, ThemeData theme) {
    final p = result.program!;
    final workoutDays = p.days.where((d) => !d.isRestDay).toList();
    final restDays = p.days.where((d) => d.isRestDay).toList();
    final totalExercises =
        workoutDays.fold<int>(0, (sum, d) => sum + d.exercises.length);
      final estimatedMin = workoutDays.fold<int>(0, (sum, d) {
        final dayMin = d.exercises.fold<int>(0, (s, e) {
          return s + e.sets * 2 + (e.restSeconds ~/ 60);
        });
        return sum + dayMin.clamp(0, 999);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Program Ozeti'),
        _InfoRow('Isim', p.name),
        _InfoRow('Split', result.splitType),
        _InfoRow('Toplam gun', '${p.days.length} (${workoutDays.length} antrenman + ${restDays.length} dinlenme)'),
        _InfoRow('Toplam egzersiz', '$totalExercises'),
        _InfoRow('Tahmini sure', '~$estimatedMin dk/hafta'),
      ],
    );
  }

  Widget _buildRules(UserProfile profile, ThemeData theme) {
    final exp = ExperienceRules.get(profile.experienceLevel);
    final goal = GoalRules.get(profile.goal);
    final duration = DurationRules.getMaxExercises(profile.sessionDuration);
    final maxSets = DurationRules.getMaxSetsPerExercise(profile.sessionDuration);
    final splitType = ExperienceRules.getSplitType(profile.experienceLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Uygulanan Kurallar'),
        _InfoRow('Deneyim', '${profile.experienceLevel.name} → ${splitType.name} split'),
        _InfoRow('Set araligi', '${exp.setsRange} (max $maxSets/egzersiz)'),
        _InfoRow('Tekrar', goal.repsRange),
        _InfoRow('Dinlenme', '${exp.restSeconds}s (set), ${goal.restSeconds}s (hedef)'),
        _InfoRow('Max egzersiz', '$duration (${profile.sessionDuration}dk)'),
        _InfoRow('Aktivite carpani', profile.activityLevel.name),
        _InfoRow('Lokasyon', profile.location.name),
      ],
    );
  }

  Widget _buildDayList(Program program, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Gun Detayi (Ilk Hafta)'),
        const SizedBox(height: 8),
        ...program.days.take(7).map((day) => _buildDayCard(day, theme)),
      ],
    );
  }

  Widget _buildDayCard(ProgramDay day, ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: day.isRestDay
            ? Colors.grey.shade100
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: day.isRestDay ? Colors.grey : const Color(0xFF1D9E75),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Gun ${day.dayNumber}: ${day.focus}',
                style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: day.isRestDay ? Colors.grey : null),
              ),
            ],
          ),
          if (!day.isRestDay && day.exercises.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...day.exercises.map((pe) {
              final phaseColor = switch (pe.phase) {
                'warmup' => Colors.orange,
                'cooldown' => Colors.teal,
                _ => null,
              };
              return Padding(
                padding: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
                child: Row(
                  children: [
                    if (phaseColor != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: phaseColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          pe.phase == 'warmup' ? 'ISINMA' : 'SOGUMA',
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: phaseColor),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        pe.exercise.name,
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${pe.sets}x${pe.reps}',
                      style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _ErrorBox(String msg) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(msg, style: const TextStyle(color: Colors.red, fontSize: 12)),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(title,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 120,
              child: Text('$label:',
                  style: Theme.of(context).textTheme.bodySmall)),
          Expanded(
              child: Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _ProfileResult {
  final String label;
  final UserProfile profile;
  final Program? program;
  final String? error;

  _ProfileResult({
    required this.label,
    required this.profile,
    this.program,
    this.error,
  });

  String get splitType {
    if (program == null) return '-';
    final split = ExperienceRules.getSplitType(profile.experienceLevel);
    return split.name;
  }
}
