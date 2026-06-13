import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/viewmodels/auth_notifier.dart';
import '../../../program_generation/data/repositories/program_repository_impl.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Profili Duzenle'),
            subtitle: const Text('Onboarding bilgilerini guncelle'),
            onTap: () => context.go('/onboarding'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Programi Sifirla'),
            subtitle: const Text('Aktif programi ve verileri sil'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Emin misiniz?'),
                  content: const Text(
                    'Tum program ve antrenman verileri silinecek.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Iptal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Sil'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                try {
                  final repo = ProgramRepositoryImpl(
                    exerciseRepository: ExerciseRepositoryImpl(),
                  );
                  final program = await repo.getActiveProgram();
                  if (program != null) {
                    await repo.deleteProgram(program.id);
                  }
                } catch (_) {}
                if (context.mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Program sifirlandi')),
                  );
                }
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cikis Yap',
                style: TextStyle(color: Colors.red)),
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Go Up v1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
