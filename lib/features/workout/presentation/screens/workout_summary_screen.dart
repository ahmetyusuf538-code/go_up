import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/workout_notifier.dart';

class WorkoutSummaryScreen extends ConsumerWidget {
  final int sessionId;
  const WorkoutSummaryScreen({super.key, required this.sessionId});

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(workoutSessionProvider(sessionId));
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antrenman Ozeti'),
        automaticallyImplyLeading: false,
      ),
      body: sessionAsync.when(
        data: (session) {
          if (session == null) {
            return const Center(child: Text('Session not found'));
          }

          final easyCount =
              session.setLogs.where((s) => s.difficulty == 'easy').length;
          final normalCount =
              session.setLogs.where((s) => s.difficulty == 'normal').length;
          final hardCount =
              session.setLogs.where((s) => s.difficulty == 'hard').length;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D9E75).withAlpha(30),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_rounded,
                          color: Color(0xFF1D9E75), size: 48),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tebrikler!',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Antrenman tamamlandi.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 28),

                    _SummaryCard(
                      title: 'Tamamlanan Egzersiz',
                      value: '${session.setLogs.length}',
                      icon: Icons.fitness_center_rounded,
                    ),
                    const SizedBox(height: 10),
                    _SummaryCard(
                      title: 'Sure',
                      value: _formatDuration(session.durationSeconds),
                      icon: Icons.timer_outlined,
                    ),
                    const SizedBox(height: 22),

                    if (session.setLogs.isNotEmpty) ...[
                      Text(
                        'Zorluk Geri Bildirimi',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _DifficultyBar(
                            label: 'Kolay',
                            emoji: '😊',
                            count: easyCount,
                            total: session.setLogs.length,
                            color: const Color(0xFF1D9E75),
                          ),
                          const SizedBox(width: 8),
                          _DifficultyBar(
                            label: 'Normal',
                            emoji: '👍',
                            count: normalCount,
                            total: session.setLogs.length,
                            color: const Color(0xFF7F77DD),
                          ),
                          const SizedBox(width: 8),
                          _DifficultyBar(
                            label: 'Zor',
                            emoji: '😤',
                            count: hardCount,
                            total: session.setLogs.length,
                            color: const Color(0xFFE24B4A),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.go('/main'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF7F77DD),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Ana Sayfaya Don',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Hata: $error')),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w500)),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DifficultyBar extends StatelessWidget {
  final String label;
  final String emoji;
  final int count;
  final int total;
  final Color color;

  const _DifficultyBar({
    required this.label,
    required this.emoji,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
