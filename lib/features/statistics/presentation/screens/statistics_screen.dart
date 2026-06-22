import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../workout/domain/models/set_log.dart';
import '../../../workout/domain/models/workout_session.dart';
import '../../domain/models/daily_summary.dart';
import '../../domain/models/workout_analytics.dart';
import '../viewmodels/statistics_notifier.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  late final Future<_LoadedData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData(ref);
  }

  Future<_LoadedData> _loadData(WidgetRef ref) async {
    final analyticsAsync = ref.read(workoutAnalyticsProvider.future);
    final historyAsync = ref.read(workoutHistoryProvider.future);
    return _LoadedData(
      analytics: await analyticsAsync,
      history: await historyAsync,
    );
  }

  double _averageDifficulty(Map<String, int> counts) {
    final values = counts.entries.expand((e) {
      final weight = switch (e.key) {
        'easy' => 1,
        'hard' => 3,
        _ => 2,
      };
      return List.generate(e.value, (_) => weight);
    }).toList();
    if (values.isEmpty) return 0.0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  // Best day is computed from the last 7 days (weeklyProgress) per the new analytics contract.
  String _bestDay(List<DailySummary> weekly) {
    if (weekly.every((d) => d.workoutCount == 0)) return '-';
    final best = weekly.reduce((a, b) => a.workoutCount > b.workoutCount ? a : b);
    const names = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return names[best.date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_LoadedData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Hata: ${snapshot.error}'));
        }
        final data = snapshot.data!;
        if (data.analytics.completedWorkouts == 0) {
          return _EmptyState(onStart: () => context.go('/main'));
        }
        return _DashboardContent(
          analytics: data.analytics,
          averageDifficulty: _averageDifficulty(data.analytics.difficultyCounts),
          bestDay: _bestDay(data.analytics.weeklyProgress),
          history: data.history,
        );
      },
    );
  }
}

class _LoadedData {
  final WorkoutAnalytics analytics;
  final List<WorkoutSession> history;
  const _LoadedData({required this.analytics, required this.history});
}

class _DashboardContent extends StatelessWidget {
  final WorkoutAnalytics analytics;
  final double averageDifficulty;
  final String bestDay;
  final List<WorkoutSession> history;

  const _DashboardContent({
    required this.analytics,
    required this.averageDifficulty,
    required this.bestDay,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColors = _cardColorSet(isDark);
    final exerciseFrequency = Map<String, int>.fromEntries(
      analytics.topExercises.map((e) => MapEntry(e.exerciseId, e.count)),
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              _buildStreakBanner(),
              const SizedBox(height: 14),

              _buildMonthlyComparison(context),
              const SizedBox(height: 14),

              const _SectionTitle('Son 30 Gun'),
              const SizedBox(height: 8),
              _buildHeatmap(context),
              const SizedBox(height: 14),

              const _SectionTitle('Bu Hafta'),
              const SizedBox(height: 8),
              _WeeklyChart(
                  progress: analytics.weeklyProgress,
                  maxBarHeight: 80),

              const SizedBox(height: 14),
              const _SectionTitle('En Cok Yapilan Egzersizler'),
              const SizedBox(height: 8),
              if (exerciseFrequency.isNotEmpty)
                ..._topExercises(exerciseFrequency, context)
              else
                const _EmptyHint('Henuz egzersiz verisi yok.'),

              const SizedBox(height: 14),
              const _SectionTitle('Ozet'),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.6,
                children: [
                  _StatCard(
                    icon: Icons.fitness_center_rounded,
                    value: '${analytics.completedWorkouts}',
                    label: 'Antrenman',
                    color: cardColors[0],
                  ),
                  _StatCard(
                    icon: Icons.repeat_rounded,
                    value: '${analytics.totalSets}',
                    label: 'Egzersiz',
                    color: cardColors[1],
                  ),
                  _StatCard(
                    icon: Icons.timer_rounded,
                    value: _formatMinutes(analytics.totalDurationSeconds ~/ 60),
                    label: 'Sure',
                    color: cardColors[2],
                  ),
                  _StatCard(
                    icon: Icons.star_rounded,
                    value: averageDifficulty.toStringAsFixed(1),
                    label: 'Ort. Zorluk',
                    color: cardColors[3],
                  ),
                  _StatCard(
                    icon: Icons.calendar_today_rounded,
                    value: bestDay,
                    label: 'En Iyi Gun',
                    color: cardColors[4],
                  ),
                  _StatCard(
                    icon: Icons.trending_up_rounded,
                    value: '%${(analytics.completionRate * 100).toInt()}',
                    label: 'Tamamlama',
                    color: cardColors[5],
                  ),
                ],
              ),

              const SizedBox(height: 14),
              const _SectionTitle('Son Antrenmanlar'),
              const SizedBox(height: 8),
              if (history.isNotEmpty)
                ...history.take(5).map((s) => _HistoryCard(session: s))
              else
                const _EmptyHint('Henuz tamamlanmis antrenman yok.'),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStreakBanner() {
    final hasStreak = analytics.currentStreak > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF7043), Color(0xFFFFA726)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasStreak ? 'Mevcut Seri: ${analytics.currentStreak} gün' : 'Bugün başla! 🔥',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'En İyi Seri: ${analytics.longestStreak} gün',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withAlpha(200),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyComparison(BuildContext context) {
    final thisMonthLabel = _monthName(DateTime.now().month);
    final lastMonthLabel =
        _monthName(DateTime.now().month == 1 ? 12 : DateTime.now().month - 1);

    final sessionTrend = analytics.thisMonth.sessions - analytics.lastMonth.sessions;

    return Row(
      children: [
        Expanded(
          child: _MonthCard(
            label: 'Bu Ay ($thisMonthLabel)',
            sessions: analytics.thisMonth.sessions,
            minutes: analytics.thisMonth.minutes,
            accent: const Color(0xFF1D9E75),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MonthCard(
            label: 'Geçen Ay ($lastMonthLabel)',
            sessions: analytics.lastMonth.sessions,
            minutes: analytics.lastMonth.minutes,
            accent: Colors.grey,
            trend: sessionTrend != 0 ? sessionTrend : null,
          ),
        ),
      ],
    );
  }

  Widget _buildHeatmap(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(
        30,
        (i) => DateTime(today.year, today.month, today.day)
            .subtract(Duration(days: 29 - i)));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📅 Son 30 Gün',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: days.map((day) {
              final point = analytics.monthlyHeatmap.firstWhere(
                (p) =>
                    p.date.year == day.year &&
                    p.date.month == day.month &&
                    p.date.day == day.day,
                orElse: () => DailySummary(date: day),
              );
              final intensity = point.exerciseCount;
              final color = intensity == 0
                  ? Colors.grey[850]!
                  : intensity <= 3
                      ? Colors.green[800]!
                      : intensity <= 6
                          ? Colors.green[600]!
                          : Colors.green[400]!;
              return Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Az',
                  style: TextStyle(fontSize: 10, color: Colors.grey)),
              ...[
                Colors.grey[850]!,
                Colors.green[800]!,
                Colors.green[600]!,
                Colors.green[400]!
              ].map((c) => Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                      color: c, borderRadius: BorderRadius.circular(2)))),
              const Text('Çok',
                  style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'
    ];
    return names[month - 1];
  }

  List<Color> _cardColorSet(bool isDark) {
    if (isDark) {
      return const [
        Color(0xFF64B5F6),
        Color(0xFF81C784),
        Color(0xFFFFB74D),
        Color(0xFFBA68C8),
        Color(0xFFE57373),
        Color(0xFF4DB6AC),
      ];
    }
    return const [
      Color(0xFF1565C0),
      Color(0xFF2E7D32),
      Color(0xFFE65100),
      Color(0xFF6A1B9A),
      Color(0xFFC62828),
      Color(0xFF00695C),
    ];
  }

  List<Widget> _topExercises(
      Map<String, int> freq, BuildContext context) {
    final top5 = freq.entries.take(5).toList();
    final maxVal = top5.isNotEmpty ? top5.first.value : 1;

    return top5.map((e) {
      final fraction = maxVal > 0 ? e.value / maxVal : 0.0;
      final displayName =
          e.key.replaceAll('ex_', '').replaceAll('_', ' ');
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                displayName,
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
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  valueColor:
                      const AlwaysStoppedAnimation(Color(0xFF7F77DD)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 24,
              child: Text(
                '${e.value}',
                textAlign: TextAlign.right,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  String _formatMinutes(int minutes) {
    if (minutes < 60) return '$minutes dk';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}s ${m}dk';
  }
}

class _WeeklyChart extends StatelessWidget {
  final List<DailySummary> progress;
  final double maxBarHeight;

  const _WeeklyChart({required this.progress, this.maxBarHeight = 100});

  @override
  Widget build(BuildContext context) {
    final maxExercises = progress
        .map((p) => p.exerciseCount)
        .fold<int>(0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: progress.map((p) {
              final height = maxExercises > 0
                  ? (p.exerciseCount / maxExercises * maxBarHeight).clamp(8.0, maxBarHeight)
                  : 8.0;
              final color = p.exerciseCount > 0
                  ? const Color(0xFF7F77DD)
                  : Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withAlpha(180);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Text(
                        '${p.exerciseCount}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: p.exerciseCount > 0
                              ? const Color(0xFF7F77DD)
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        height: height,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _dayLabel(p.date),
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (maxExercises == 0) ...[
            const SizedBox(height: 8),
            Text(
              'Bu hafta henuz egzersiz yapilmadi.',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _dayLabel(DateTime date) {
    const names = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    return names[date.weekday - 1];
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: color.withAlpha(180)),
          ),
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
      if (easy > 0)
        _MiniChip(label: '😊 $easy', color: const Color(0xFF1D9E75)),
      if (normal > 0)
        _MiniChip(label: '👍 $normal', color: const Color(0xFF7F77DD)),
      if (hard > 0)
        _MiniChip(label: '😤 $hard', color: const Color(0xFFE24B4A)),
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
          Icon(icon,
              size: 12,
              color:
                  color ?? Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 2),
        ],
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: color ??
                    Theme.of(context).colorScheme.onSurfaceVariant)),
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
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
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
              ?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
    );
  }
}

class _MonthCard extends StatelessWidget {
  final String label;
  final int sessions;
  final int minutes;
  final Color accent;
  final int? trend;

  const _MonthCard({
    required this.label,
    required this.sessions,
    required this.minutes,
    required this.accent,
    this.trend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: accent)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.fitness_center_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text('$sessions',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              if (trend != null) ...[
                const SizedBox(width: 6),
                Icon(
                    trend! > 0
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 14,
                    color: trend! > 0 ? const Color(0xFF1D9E75) : Colors.red),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text('$minutes dk',
              style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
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
