import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/program_notifier.dart';

class ProgramVariantSelectionScreen extends ConsumerWidget {
  const ProgramVariantSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final variantsAsync = ref.watch(programVariantsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Program Sec')),
      body: variantsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (variants) {
          if (variants == null || variants.isEmpty) {
            return const Center(child: Text('Program bulunamadi'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: variants.length,
            itemBuilder: (context, index) {
              final v = variants[index];
              final workoutDays = v.days.where((d) => !d.isRestDay).toList();
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Varyant ${String.fromCharCode(65 + index)}',
                            style: Theme.of(context).textTheme.titleLarge),
                          Text('${workoutDays.length} gun',
                            style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...workoutDays.map((day) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Expanded(child: Text(day.focus,
                              style: const TextStyle(fontWeight: FontWeight.w600))),
                            Text('${day.exercises.length} egzersiz',
                              style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                          ],
                        ),
                      )),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            await ref.read(programVariantsProvider.notifier).selectVariant(index);
                            ref.invalidate(activeProgramProvider);
                            if (context.mounted) context.pop();
                          },
                          child: const Text('Bu Programi Sec'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
