import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/workout_stats.dart';
import '../viewmodels/statistics_notifier.dart';
import '../../../workout/domain/models/workout_session.dart';
import '../../../workout/domain/models/set_log.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(workoutStatsProvider);
    final historyAsync = ref.watch(workoutHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ilerleme')),
      body: statsAsync.when(
        data: (stats) => historyAsync.when(
          data: (history) => stats.isEmpty
              ? _EmptyState(onStart: () => context.go('/main'))
              : _DashboardContent(stats: stats, history: history),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/progress/add'),
        icon: const Icon(Icons.add),
        label: const Text('Olcum Ekle'),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final WorkoutStats stats;
  final List<WorkoutSession> history;

  const _DashboardContent({required this.stats, required this.history});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      children: [
        const _SectionTitle('Ozet'),
        const SizedBox(height: 8),
        Row(
          children: [
            _StatCard(
                icon: Icons.fitness_center_rounded,
                value: '${stats.totalWorkouts}',
                label: 'Antrenman',
                color: const Color(0xFF7F77DD)),
            const SizedBox(width: 10),
            _StatCard(
                icon: Icons.calendar_today_rounded,
                value: '${stats.thisWeekWorkouts}',
                label: 'Bu Hafta',
                color: const Color(0xFF1D9E75)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _StatCard(
                icon: Icons.local_fire_department_rounded,
                value: '${stats.currentStreak}',
                label: 'Gun Streak',
                color: const Color(0xFFE67E22)),
            const SizedBox(width: 10),
            _StatCard(
                icon: Icons.timer_rounded,
                value: _formatMin(stats.totalDurationSeconds),
                label: 'Toplam Sure',
                color: const Color(0xFF3498DB)),
          ],
        ),

        const SizedBox(height: 20),
        const _SectionTitle('Zorluk Dagilimi'),
        const SizedBox(height: 8),
        if (_totalDifficulty(stats.difficultyCounts) > 0)
          _DifficultyOverview(counts: stats.difficultyCounts)
        else
          const _EmptyHint('Henuz geri bildirim verisi yok.'),

        const SizedBox(height: 20),
        const _SectionTitle('En Cok Yapilan Egzersizler'),
        const SizedBox(height: 8),
        if (stats.topExercises.isNotEmpty)
          ...stats.topExercises.map((e) => _ExerciseRow(
                exerciseId: e.exerciseId,
                count: e.count,
                total: stats.topExercises.first.count,
              ))
        else
          const _EmptyHint('Henuz egzersiz verisi yok.'),

        const SizedBox(height: 20),
        const _SectionTitle('Son Antrenmanlar'),
        const SizedBox(height: 8),
        if (history.isNotEmpty)
          ...history.take(5).map((s) => _HistoryCard(session: s))
        else
          const _EmptyHint('Henuz tamamlanmis antrenman yok.'),
      ],
    );
  }

  int _totalDifficulty(Map<String, int> counts) =>
      (counts['easy'] ?? 0) + (counts['normal'] ?? 0) + (counts['hard'] ?? 0);

  String _formatMin(int seconds) {
    final m = seconds ~/ 60;
    if (m < 60) return '$m dk';
    final h = m ~/ 60;
    final rm = m % 60;
    return '${h}s ${rm}dk';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color)),
            Text(label,
                style: TextStyle(fontSize: 11, color: color.withAlpha(180))),
          ],
        ),
      ),
    );
  }
}

class _DifficultyOverview extends StatelessWidget {
  final Map<String, int> counts;

  const _DifficultyOverview({required this.counts});

  @override
  Widget build(BuildContext context) {
    final easy = counts['easy'] ?? 0;
    final normal = counts['normal'] ?? 0;
    final hard = counts['hard'] ?? 0;
    final total = easy + normal + hard;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _DiffBar(label: 'Kolay', emoji: '😊', count: easy, total: total,
                  color: const Color(0xFF1D9E75)),
              const SizedBox(width: 8),
              _DiffBar(label: 'Normal', emoji: '👍', count: normal, total: total,
                  color: const Color(0xFF7F77DD)),
              const SizedBox(width: 8),
              _DiffBar(label: 'Zor', emoji: '😤', count: hard, total: total,
                  color: const Color(0xFFE24B4A)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  if (easy > 0)
                    Flexible(
                        flex: easy,
                        child: Container(color: const Color(0xFF1D9E75))),
                  if (normal > 0)
                    Flexible(
                        flex: normal,
                        child: Container(color: const Color(0xFF7F77DD))),
                  if (hard > 0)
                    Flexible(
                        flex: hard,
                        child: Container(color: const Color(0xFFE24B4A))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiffBar extends StatelessWidget {
  final String label;
  final String emoji;
  final int count;
  final int total;
  final Color color;

  const _DiffBar({
    required this.label,
    required this.emoji,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          Text('$count', style: TextStyle(fontWeight: FontWeight.w700, color: color)),
          Text(label, style: TextStyle(fontSize: 10, color: color)),
        ],
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  final String exerciseId;
  final int count;
  final int total;

  const _ExerciseRow({
    required this.exerciseId,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              exerciseId.replaceAll('ex_', '').replaceAll('_', ' '),
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 14,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor:
                    const AlwaysStoppedAnimation(Color(0xFF7F77DD)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
              width: 24,
              child: Text('$count',
                  textAlign: TextAlign.right,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final WorkoutSession session;

  const _HistoryCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final date = session.completedAt ?? session.startedAt;
    final durationMin = session.durationSeconds ~/ 60;
    final setLogs = session.setLogs;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF1D9E75), size: 18),
                const SizedBox(width: 8),
                Text(
                  '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text('$durationMin dk',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _MiniChip(
                    icon: Icons.fitness_center_outlined,
                    label: '${setLogs.length} egzersiz'),
                const SizedBox(width: 12),
                ..._difficultyChips(setLogs),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _difficultyChips(List<SetLog> setLogs) {
    final easy = setLogs.where((l) => l.difficulty == 'easy').length;
    final normal = setLogs.where((l) => l.difficulty == 'normal').length;
    final hard = setLogs.where((l) => l.difficulty == 'hard').length;

    return [
      if (easy > 0) _MiniChip(label: '😊 $easy', color: const Color(0xFF1D9E75)),
      if (normal > 0) _MiniChip(label: '👍 $normal', color: const Color(0xFF7F77DD)),
      if (hard > 0) _MiniChip(label: '😤 $hard', color: const Color(0xFFE24B4A)),
    ];
  }
}

class _MiniChip extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color? color;

  const _MiniChip({this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: color ?? Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 2),
        ],
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: color ?? Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onStart;

  const _EmptyState({required this.onStart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF7F77DD).withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.trending_up_rounded,
                  color: Color(0xFF7F77DD), size: 40),
            ),
            const SizedBox(height: 20),
            Text('Henuz veri yok',
                style:
                    theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'Antrenmanlara basladikca burada\nilerlemeni gorebileceksin.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.fitness_center),
              label: const Text('Programa Git'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700));
  }
}
