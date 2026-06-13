import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../viewmodels/progress_notifier.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measurementsAsync = ref.watch(allMeasurementsProvider);

    return Stack(
      children: [
        measurementsAsync.when(
          data: (measurements) {
            if (measurements.isEmpty) {
              return const Center(child: Text('Henuz olcum kaydedilmedi'));
            }
            return ListView.builder(
              itemCount: measurements.length,
              itemBuilder: (context, index) {
                final m = measurements[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('dd.MM.yyyy').format(m.date),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 16,
                          runSpacing: 4,
                          children: [
                            if (m.weight != null)
                              _chip('Kilo', '${m.weight} kg'),
                            if (m.waist != null)
                              _chip('Bel', '${m.waist} cm'),
                            if (m.chest != null)
                              _chip('Gogus', '${m.chest} cm'),
                            if (m.arm != null) _chip('Kol', '${m.arm} cm'),
                            if (m.thigh != null)
                              _chip('Bacak', '${m.thigh} cm'),
                            if (m.calf != null)
                              _chip('Baldır', '${m.calf} cm'),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: () => context.push('/progress/add'),
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, String value) {
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: Colors.grey[200],
    );
  }
}
