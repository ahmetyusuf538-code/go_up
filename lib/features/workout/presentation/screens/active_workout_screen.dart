import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/data/user_preferences.dart';
import '../../../../core/domain/enums.dart';
import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../program_generation/data/repositories/program_repository_impl.dart';
import '../../../program_generation/domain/models/program_day.dart';
import '../../../program_generation/domain/models/program_exercise.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../../domain/repositories/workout_repository.dart';
import '../viewmodels/workout_notifier.dart';
import '../widgets/exercise_timer.dart';
import '../widgets/exercise_visualization.dart';
import '../../../movement_engine/domain/exercise_mapper.dart';
import '../../../movement_engine/presentation/narrative_text.dart';
import '../models/workout_phase.dart';
import '../viewmodels/workout_phase_notifier.dart';
import '../widgets/phases/preparation_phase.dart';
import '../widgets/phases/rest_phase.dart';
import '../widgets/phases/completed_phase.dart';
import '../services/session_clock.dart';
import '../services/workout_audio_coordinator.dart';

@visibleForTesting
WorkoutExerciseData programExerciseToWorkoutData(ProgramExercise pe) {
  return WorkoutExerciseData(
    id: pe.exercise.id,
    name: pe.exercise.name,
    defaultSets: pe.sets,
    defaultReps: int.tryParse(pe.reps) ?? 12,
    durationSeconds: pe.exercise.durationSeconds,
    restSeconds: pe.restSeconds,
    equipment: pe.exercise.equipment.name,
  );
}

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const ActiveWorkoutScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen>
    with WidgetsBindingObserver {
  WorkoutPhaseNotifier? _phaseNotifier;
  VoidCallback? _phaseListener;
  late List<WorkoutExerciseData> _exerciseDataList;
  ProgramDay? _day;
  bool _isLoading = true;
  String? _error;
  bool _isCompleting = false;
  bool _timedExerciseCompleted = false;
  final List<String> _difficulties = [];
  WorkoutRepository? _repository;
  final SessionClock _sessionClock = SessionClock();
  WorkoutAudioCoordinator? _audioCoordinator;

  int get _currentExerciseIndex => _phaseNotifier!.state.currentExerciseIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _repository = WorkoutRepositoryImpl();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final loadStopwatch = Stopwatch()..start();
    try {
      final repository = _repository!;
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
      final programByIdFuture = programRepository.getProgramById(session.programId);
      final activeProgramFuture = programRepository.getActiveProgram();
      var program = await programByIdFuture;
      program ??= await activeProgramFuture;
      final day = program?.days.firstWhere(
        (d) => d.id == session.dayId,
        orElse: () => throw Exception('Gun bulunamadi'),
      );
      if (day == null) throw Exception('Gun bulunamadi');

      final adaptedDay = await _applyAdaptations(day);

      _exerciseDataList = adaptedDay.exercises
          .where((e) => e.phase == 'main')
          .map(programExerciseToWorkoutData)
          .toList();

      if (_exerciseDataList.isEmpty) {
        _exerciseDataList = adaptedDay.exercises
            .map(programExerciseToWorkoutData)
            .toList();
      }

      final restOverride = await UserPreferences.getRestSeconds();
      final WorkoutPhaseNotifier notifier;
      if (session.lastSavedAt != null && !session.isCompleted) {
        notifier = WorkoutPhaseNotifier.resume(
          session: session,
          exercises: _exerciseDataList,
          onWorkoutComplete: _finishWorkout,
          onTimedExerciseCompleted: _onTimedExerciseCompleted,
          restSecondsOverride: restOverride,
        );
      } else {
        notifier = WorkoutPhaseNotifier(
          exercises: _exerciseDataList,
          onWorkoutComplete: _finishWorkout,
          onTimedExerciseCompleted: _onTimedExerciseCompleted,
          startIndex: session.currentExerciseIndex,
          restSecondsOverride: restOverride,
        );
      }
      notifier.attachClock(_sessionClock);
      _sessionClock.start();

      _audioCoordinator = WorkoutAudioCoordinator(_sessionClock, notifier);
      await _audioCoordinator!.init();
      _audioCoordinator!.startListening();

      _phaseListener = () {
        setState(() {});
        _saveSnapshot();
      };
      notifier.addListener(_phaseListener!);
      _phaseNotifier = notifier;

      debugPrint(
        'Workout session loaded in ${loadStopwatch.elapsedMilliseconds}ms, '
        'exercises: ${_exerciseDataList.length}',
      );

      setState(() {
        _day = adaptedDay;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Workout session load failed after ${loadStopwatch.elapsedMilliseconds}ms: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSnapshot() async {
    if (_phaseNotifier == null || _repository == null) return;
    try {
      final snapshot = _phaseNotifier!.toSnapshot();
      final repository = _repository!;
      final session = await repository.getWorkoutSession(widget.sessionId);
      if (session == null) return;

      final now = DateTime.now();
      final lastSaved = session.lastSavedAt ?? session.startedAt;
      final elapsed = session.isPaused ? 0 : now.difference(lastSaved).inSeconds;

      await repository.saveWorkoutSnapshot(
        widget.sessionId,
        {
          ...snapshot,
          'durationSeconds': session.durationSeconds + elapsed,
        },
      );
    } catch (e, st) {
      debugPrint('Failed to save workout snapshot: $e\n$st');
    }
  }

  void _onTimedExerciseCompleted() {
    if (mounted) {
      setState(() => _timedExerciseCompleted = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final notifier = _phaseNotifier;
    final listener = _phaseListener;
    if (notifier != null && listener != null) {
      notifier.removeListener(listener);
      notifier.dispose();
    }
    _audioCoordinator?.dispose();
    _sessionClock.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifier = _phaseNotifier;
    if (notifier == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      notifier.pauseExercise(background: true);
    } else if (state == AppLifecycleState.resumed) {
      notifier.handleAppForegrounded();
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

  Future<void> _completeWithDifficulty(String difficulty) async {
    final exercise = _currentExercise;
    if (exercise == null || _isCompleting) return;

    setState(() => _isCompleting = true);

    final reps = exercise.exercise.exerciseType == ExerciseType.timed
        ? (exercise.exercise.durationSeconds ?? 0)
        : int.tryParse(exercise.reps) ?? 0;

    try {
      final notifier = ref.read(workoutNotifierProvider.notifier);
      await notifier.completeExerciseSets(
        sessionId: widget.sessionId,
        exerciseId: exercise.exercise.id,
        reps: reps,
        difficulty: difficulty,
        setsCompleted: exercise.sets,
      );
      _difficulties.add(difficulty);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kayit basarisiz, tekrar dene')),
      );
      setState(() => _isCompleting = false);
      return;
    }

    _phaseNotifier!.forceCompleteSet();

    setState(() {
      _isCompleting = false;
      _timedExerciseCompleted = false;
    });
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
        content: const Text('Kaydedilmemis ilerleme silinebilir.'),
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

  int _parseReps(ProgramExercise exercise) {
    return int.tryParse(exercise.reps) ?? 0;
  }

  Future<ProgramDay> _applyAdaptations(ProgramDay day) async {
    final adaptRepo = AdaptationRepositoryImpl();
    final adaptations = await adaptRepo.getAllAdaptations();

    final adaptedExercises = day.exercises.map((pe) {
      final adaptation = adaptations[pe.exercise.id];
      if (adaptation == null) return pe;

      final adj = adaptation.adjustment;
      if (adj == 1) {
        return pe.copyWith(sets: pe.sets + 1);
      } else if (adj == -1) {
        return pe.copyWith(sets: (pe.sets - 1).clamp(1, 99));
      }
      return pe;
    }).toList();

    return day.copyWith(exercises: adaptedExercises);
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

    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final exit = await _onBackPressed();
          if (exit && context.mounted) context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF121212),
        body: SafeArea(
          child: Column(
            children: [
              if (_phaseNotifier!.state.phase != WorkoutPhase.finished)
                _buildProgressBar(theme, colorScheme),
              Expanded(child: _buildBody(theme, colorScheme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        children: [
          Row(
            children: [
              ...List.generate(_day!.exercises.length, (i) {
                final isDone = i < _currentExerciseIndex;
                final isActive = i == _currentExerciseIndex;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 4),
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: isDone
                          ? const Color(0xFF1D9E75)
                          : isActive
                              ? const Color(0xFF7F77DD)
                              : colorScheme.outlineVariant,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${_currentExerciseIndex + 1} / ${_day!.exercises.length}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    final exercise = _currentExercise;
    if (exercise == null) return _buildFinishContent(theme, colorScheme);

    final phaseState = _phaseNotifier!.state;
    final card = _resolvePhaseCard(phaseState, theme, colorScheme);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: card,
    );
  }

  Widget _resolvePhaseCard(WorkoutState phaseState, ThemeData theme, ColorScheme colorScheme) {
    final key = ValueKey('${phaseState.phase.name}_${phaseState.currentExerciseId}');

    switch (phaseState.phase) {
      case WorkoutPhase.preparation:
        return KeyedSubtree(
          key: key,
          child: PreparationPhase(
            countdown: phaseState.preparationCountdown,
            exerciseName: phaseState.currentExerciseName,
            currentIndex: phaseState.currentExerciseIndex,
            totalExercises: phaseState.totalExercises,
            onSkip: () => _phaseNotifier!.skipPreparation(),
          ),
        );
      case WorkoutPhase.rest:
        return KeyedSubtree(
          key: key,
          child: RestPhase(
            countdown: phaseState.restCountdown,
            currentSet: phaseState.setState.currentSet,
            totalSets: phaseState.setState.totalSets,
            onSkip: () => _phaseNotifier!.skipRest(),
          ),
        );
      case WorkoutPhase.completed:
        return KeyedSubtree(
          key: key,
          child: CompletedPhase(
            completedExerciseName: phaseState.currentExerciseName,
            nextExerciseName: phaseState.nextExerciseName,
            nextExerciseId: phaseState.nextExerciseId,
            currentIndex: phaseState.currentExerciseIndex,
            totalExercises: phaseState.totalExercises,
            onNext: () {
              setState(() => _timedExerciseCompleted = false);
              _phaseNotifier!.goToNextExercise();
              _audioCoordinator?.onPhaseChange(WorkoutPhase.preparation);
              ref.read(workoutNotifierProvider.notifier).saveWorkoutProgress(
                  widget.sessionId, _phaseNotifier!.state.currentExerciseIndex);
            },
          ),
        );
      case WorkoutPhase.finished:
        return KeyedSubtree(
          key: key,
          child: _buildFinishContent(theme, colorScheme),
        );
      case WorkoutPhase.exercise:
        return KeyedSubtree(
          key: key,
          child: _buildExistingExerciseContent(theme, colorScheme),
        );
    }
  }

  Widget _buildExistingExerciseContent(
      ThemeData theme, ColorScheme colorScheme) {
    final exercise = _currentExercise;
    if (exercise == null) return const SizedBox.shrink();
    final nextExercise = _nextExercise;

    final phaseColor = switch (exercise.phase) {
      'warmup' => Colors.orange,
      'cooldown' => Colors.teal,
      _ => const Color(0xFF7F77DD),
    };
    final phaseLabel = switch (exercise.phase) {
      'warmup' => 'ISINMA',
      'cooldown' => 'SOGUMA',
      _ => 'ANA ANTRENMAN',
    };

    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: phaseColor.withAlpha(30),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(phaseLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: phaseColor,
              )),
        ),
        ExerciseVisualization(
          exerciseId: exercise.exercise.id,
          exerciseName: exercise.exercise.name,
          height: 220,
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (exercise.exercise.exerciseType == ExerciseType.timed)
                    ExerciseTimer(
                      remainingSeconds: _phaseNotifier!.state.exerciseCountdown,
                      totalSeconds: exercise.exercise.durationSeconds ?? 30,
                      isPaused: _phaseNotifier!.isPaused,
                      isCompleted: _timedExerciseCompleted,
                      onTogglePause: () {
                        if (_phaseNotifier!.isPaused) {
                          _phaseNotifier!.resumeExercise();
                        } else {
                          _phaseNotifier!.pauseExercise();
                        }
                      },
                    )
                  else
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: phaseColor.withAlpha(25),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${exercise.order + 1}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: phaseColor,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(exercise.exercise.name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _InfoChip(
                            icon: Icons.repeat_rounded,
                            label: '${exercise.sets} set'),
                        const SizedBox(width: 16),
                        _InfoChip(
                            icon: Icons.fitness_center_rounded,
                            label: '${exercise.reps} tekrar'),
                        if (_parseReps(exercise) > 0 &&
                            exercise.restSeconds > 0) ...[
                          const SizedBox(width: 16),
                          _InfoChip(
                              icon: Icons.timer_outlined,
                              label: '${exercise.restSeconds}s dinlenme'),
                        ],
                      ],
                    ),
                  ),
                  if (exercise.notes != null &&
                      exercise.notes!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAEEDA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 16, color: Color(0xFF633806)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(exercise.notes!,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF633806))),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (exercise.exercise.instructions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    colorScheme.surfaceContainerHighest.withAlpha(80),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yapilis:',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  ...exercise.exercise.instructions.map((step) => Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text('• $step',
                            style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant)),
                      )),
                ],
              ),
            ),
          ),
        Builder(builder: (context) {
          final mapping = getExerciseMapping(exercise.exercise.id);
          final phase = mapping.template.phase(0.5);
          final key = mapping.template.narrativeKey(phase, mapping.params);
          if (key.isEmpty) return const SizedBox.shrink();
          final text = narrativeText[key];
          if (text == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withAlpha(15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: const Color(0xFF3B82F6).withAlpha(40)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline,
                      size: 16, color: Color(0xFF3B82F6)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(text,
                        style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3B82F6))),
                  ),
                ],
              ),
            ),
          );
        }),
        if (_currentExercise?.exercise.exerciseType == ExerciseType.reps ||
            _timedExerciseCompleted) ...[
          if (_timedExerciseCompleted)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Tamamlandi!',
                  style: TextStyle(
                      color: Color(0xFF1D9E75),
                      fontWeight: FontWeight.w600,
                      fontSize: 16),
                  textAlign: TextAlign.center),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Bu egzersiz nasildi?',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              children: [
                _DifficultyButton(
                  label: 'Kolaydı',
                  emoji: '',
                  color: const Color(0xFF1D9E75),
                  enabled: !_isCompleting,
                  onTap: () => _completeWithDifficulty('easy'),
                ),
                const SizedBox(width: 10),
                _DifficultyButton(
                  label: 'Normaldi',
                  emoji: '',
                  color: const Color(0xFF7F77DD),
                  enabled: !_isCompleting,
                  onTap: () => _completeWithDifficulty('normal'),
                ),
                const SizedBox(width: 10),
                _DifficultyButton(
                  label: 'Zordu',
                  emoji: '',
                  color: const Color(0xFFE24B4A),
                  enabled: !_isCompleting,
                  onTap: () => _completeWithDifficulty('hard'),
                ),
              ],
            ),
          ),
        ],
        if (nextExercise != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Text('Sonraki: ${nextExercise.exercise.name}',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant)),
          ),
      ],
    );
  }

  Widget _buildFinishContent(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
            const SizedBox(height: 20),
            Text('Tum egzersizler tamamlandi!',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Harika bir antrenmandi.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: colorScheme.onSurfaceVariant)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _finishWorkout,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF7F77DD),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Antrenmani Bitir',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(label,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _DifficultyButton extends StatelessWidget {
  final String label;
  final String emoji;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _DifficultyButton({
    required this.label,
    required this.emoji,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withAlpha(80), width: 1.5),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
