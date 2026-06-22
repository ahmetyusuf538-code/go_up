import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/viewmodels/auth_notifier.dart';
import '../../../program_generation/data/repositories/program_repository_impl.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../../core/data/user_preferences.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int? _restSeconds;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadRestPreference();
  }

  Future<void> _loadRestPreference() async {
    final value = await UserPreferences.getRestSeconds();
    if (!mounted) return;
    setState(() {
      _restSeconds = value;
      _loaded = true;
    });
  }

  Future<void> _saveRestPreference(int? seconds) async {
    setState(() => _restSeconds = seconds);
    await UserPreferences.setRestSeconds(seconds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profilim'),
            subtitle: const Text('Profil bilgilerini goruntule ve duzenle'),
            onTap: () => context.push('/profile'),
          ),
          const Divider(),
          if (_loaded) ...[
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Set Arasi Dinlenme'),
              subtitle: Text(_restSeconds == null
                  ? 'Program onerisine gore'
                  : '${_restSeconds}s (ozel)'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  const Text('15s', style: TextStyle(fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: (_restSeconds ?? UserPreferences.defaultRestSeconds).toDouble(),
                      min: 15,
                      max: 180,
                      divisions: 11,
                      label: _restSeconds == null
                          ? 'Onerilen'
                          : '${_restSeconds}s',
                      onChanged: (v) => _saveRestPreference(v.round()),
                    ),
                  ),
                  const Text('180s', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            if (_restSeconds != null)
              TextButton(
                onPressed: () => _saveRestPreference(null),
                child: const Text('Program Onerisine Don'),
              ),
            const Divider(),
          ],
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
