import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../program_generation/data/repositories/program_repository_impl.dart';
import '../../../program_generation/domain/models/program_day.dart';
import '../../../program_generation/domain/models/program_exercise.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../../domain/models/set_log.dart';
import '../viewmodels/workout_notifier.dart';

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const ActiveWorkoutScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();
  int _currentExerciseIndex = 0;
  int _currentSetNumber = 1;
  bool _setCompleted = false;
  int _restSeconds = 0;
  Timer? _restTimer;
  bool _isResting = false;
  List<SetLog> _completedSets = [];
  ProgramDay? _day;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    _restTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSession() async {
    try {
      final repository = WorkoutRepositoryImpl();
      final session = await repository.getWorkoutSession(widget.sessionId);
      if (session == null) {
        setState(() {
          _error = 'Antrenman bulunamadi';
          _isLoading = false;
        });
        return;
      }

      final programRepository = ProgramRepositoryImpl(
        exerciseRepository: ExerciseRepositoryImpl(),
      );
      final program = await programRepository.getActiveProgram();
      final day = program?.days.firstWhere(
        (d) => d.id == session.dayId,
        orElse: () => throw Exception('Gun bulunamadi'),
      );

      setState(() {
        _day = day;
        _completedSets = session.setLogs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  ProgramExercise? get _currentExercise {
    if (_day == null || _currentExerciseIndex >= (_day!.exercises.length)) {
      return null;
    }
    return _day!.exercises[_currentExerciseIndex];
  }

  ProgramExercise? get _nextExercise {
    if (_day == null ||
        _currentExerciseIndex + 1 >= _day!.exercises.length) {
      return null;
    }
    return _day!.exercises[_currentExerciseIndex + 1];
  }

  void _startRestTimer(int seconds) {
    _restTimer?.cancel();
    setState(() {
      _isResting = true;
      _restSeconds = seconds;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _restSeconds--);
      if (_restSeconds <= 0) {
        timer.cancel();
        setState(() => _isResting = false);
      }
    });
  }

  Future<void> _completeSet() async {
    final exercise = _currentExercise;
    if (exercise == null) return;

    final reps = int.tryParse(_repsController.text);
    if (reps == null || reps <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lutfen gecerli tekrar sayisi girin')),
      );
      return;
    }

    final weight = double.tryParse(_weightController.text);

    final notifier = ref.read(workoutNotifierProvider.notifier);
    await notifier.completeSet(
      sessionId: widget.sessionId,
      exerciseId: exercise.exercise.id,
      setNumber: _currentSetNumber,
      reps: reps,
      weight: weight,
    );

    setState(() {
      _completedSets.add(SetLog(
        id: 0,
        sessionId: widget.sessionId,
        exerciseId: exercise.exercise.id,
        setNumber: _currentSetNumber,
        reps: reps,
        weight: weight,
        completed: true,
        completedAt: DateTime.now(),
      ));
      _setCompleted = true;
    });

    if (exercise.restSeconds > 0) {
      _startRestTimer(exercise.restSeconds);
    }

    _repsController.clear();
    _weightController.clear();
  }

  void _nextSet() {
    final exercise = _currentExercise;
    if (exercise == null) return;

    if (_currentSetNumber < exercise.sets) {
      setState(() {
        _currentSetNumber++;
        _setCompleted = false;
      });
    } else {
      setState(() {
        _currentExerciseIndex++;
        _currentSetNumber = 1;
        _setCompleted = false;
      });
    }
  }

  Future<void> _finishWorkout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Antrenmani Bitir?'),
        content: const Text('Antrenman tamamlandi olarak isaretlenecek.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Iptal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Bitir')),
        ],
      ),
    );
    if (confirm != true) return;

    final notifier = ref.read(workoutNotifierProvider.notifier);
    await notifier.completeWorkout(widget.sessionId);
    if (mounted) {
      context.go('/workout/summary/${widget.sessionId}');
    }
  }

  Future<bool> _onBackPressed() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Antrenmandan Cik?'),
        content: const Text('Kaydedilmemis setler silinebilir.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Devam Et')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Cik')),
        ],
      ),
    );
    return confirm == true;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hata')),
        body: Center(child: Text(_error!)),
      );
    }

    final exercise = _currentExercise;
    final nextExercise = _nextExercise;

    if (exercise == null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (!didPop) {
            final exit = await _onBackPressed();
            if (exit && context.mounted) context.pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Antrenman')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 64),
                const SizedBox(height: 16),
                const Text('Tum setler tamamlandi!',
                    style: TextStyle(fontSize: 20)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _finishWorkout,
                  child: const Text('Antrenmani Bitir'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final exit = await _onBackPressed();
          if (exit && context.mounted) context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Aktif Antrenman'),
          actions: [
            TextButton(
              onPressed: _finishWorkout,
              child: const Text('Bitir',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(exercise.exercise.name,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Set $_currentSetNumber / ${exercise.sets}',
                  style: Theme.of(context).textTheme.titleMedium),
              Text('Hedef: ${exercise.reps} tekrar',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              TextField(
                controller: _repsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tekrar *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Agirlik (kg)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _setCompleted ? null : _completeSet,
                  child: const Text('Set Tamamla'),
                ),
              ),
              if (_isResting) ...[
                const SizedBox(height: 16),
                Center(
                  child: Text('Dinlenme: $_restSeconds sn',
                      style: Theme.of(context).textTheme.headlineMedium),
                ),
              ],
              if (_setCompleted && !_isResting) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _nextSet,
                    child: const Text('Sonraki Set'),
                  ),
                ),
              ],
              const Spacer(),
              if (nextExercise != null) ...[
                const Divider(),
                const SizedBox(height: 8),
                Text('Sonraki: ${nextExercise.exercise.name}',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
