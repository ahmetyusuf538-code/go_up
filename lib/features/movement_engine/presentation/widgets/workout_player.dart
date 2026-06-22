import 'package:flutter/material.dart';
import '../../domain/movement_template.dart';
import '../../domain/models/movement_params.dart';
import '../../domain/models/movement_phase.dart';
import '../../domain/exercise_mapper.dart';
import '../../data/repositories/movement_history_repository.dart';
import '../../data/models/exercise_log.dart';
import '../../data/models/asymmetry_report.dart';
import '../../data/helpers/performance_calculator.dart';
import '../../data/helpers/asymmetry_calculator.dart';
import '../painters/skeleton_painter.dart';
import 'narrative_panel.dart';

class WorkoutPlayer extends StatefulWidget {
  final List<MovementTemplate> exercises;
  final MovementParams params;
  final MovementHistoryRepository? historyRepository;

  const WorkoutPlayer({
    super.key,
    required this.exercises,
    this.params = const MovementParams(),
    this.historyRepository,
  });

  factory WorkoutPlayer.fromExerciseIds({
    required List<String> exerciseIds,
    MovementParams baseParams = const MovementParams(),
    MovementHistoryRepository? historyRepository,
  }) {
    final exercises = <MovementTemplate>[];
    for (final id in exerciseIds) {
      final mapping = getExerciseMapping(id);
      exercises.add(mapping.template);
    }
    return WorkoutPlayer(
      exercises: exercises,
      params: baseParams,
      historyRepository: historyRepository,
    );
  }

  @override
  State<WorkoutPlayer> createState() => _WorkoutPlayerState();
}

class _WorkoutPlayerState extends State<WorkoutPlayer>
    with TickerProviderStateMixin {
  AnimationController? _controller;
  int _exerciseIndex = 0;
  int _repCount = 0;
  bool _isPlaying = true;
  final List<AsymmetryReport> _repFrameReports = [];

  MovementTemplate get _currentTemplate => widget.exercises[_exerciseIndex];

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    _controller?.dispose();
    _repCount = 0;
    _repFrameReports.clear();
    _isPlaying = true;
    final template = _currentTemplate;
    final durationMs =
        (template.baseDurationMs / widget.params.tempo).round();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: durationMs.clamp(500, 60000)),
    );

    _controller!.addListener(() {
      final t = _controller!.value;
      final phase = _currentTemplate.phase(t);
      if (phase != MovementPhase.start && phase != MovementPhase.end) {
        final instantReport = AsymmetryCalculator.analyzeInstantaneous(
          leftKnee: _currentTemplate.getLeftKneeAngle(t, widget.params),
          rightKnee: _currentTemplate.getRightKneeAngle(t, widget.params),
          leftHip: _currentTemplate.getLeftHipAngle(t, widget.params),
          rightHip: _currentTemplate.getRightHipAngle(t, widget.params),
          leftShoulder: _currentTemplate.getLeftShoulderAngle(t, widget.params),
          rightShoulder: _currentTemplate.getRightShoulderAngle(t, widget.params),
          leftElbow: _currentTemplate.getLeftElbowAngle(t, widget.params),
          rightElbow: _currentTemplate.getRightElbowAngle(t, widget.params),
        );
        _repFrameReports.add(instantReport);
      }
    });

    _controller!.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _repCount++);
        if (template.isCyclic) {
          _controller!.forward(from: 0);
        } else {
          setState(() => _isPlaying = false);
        }
      }
    });

    _controller!.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _controller!.stop();
    } else {
      if (!_currentTemplate.isCyclic && _controller!.isCompleted) {
        _controller!.forward(from: 0);
      } else {
        _controller!.forward();
      }
    }
    setState(() => _isPlaying = !_isPlaying);
  }

  void _nextExercise() {
    if (_exerciseIndex < widget.exercises.length - 1) {
      _logExercise();
      setState(() => _exerciseIndex++);
      _initController();
    }
  }

  void _previousExercise() {
    if (_exerciseIndex > 0) {
      setState(() => _exerciseIndex--);
      _initController();
    }
  }

  void _logExercise() {
    final repo = widget.historyRepository;
    if (repo == null) return;

    final template = _currentTemplate;
    final score = PerformanceCalculator.calculate(
      completedReps: _repCount,
      targetReps: template.isCyclic ? (_repCount + 1) : 1,
      params: widget.params,
      isCyclic: template.isCyclic,
    );

    final peakAsymmetry = AsymmetryCalculator.aggregatePeak(_repFrameReports);
    _repFrameReports.clear();

    final log = ExerciseLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      templateId: template.runtimeType.toString(),
      completedReps: _repCount,
      targetReps: template.isCyclic ? (_repCount + 1) : 1,
      totalDurationSeconds:
          (_controller!.duration?.inSeconds ?? 0) * (_repCount > 0 ? _repCount : 1),
      performanceScore: score,
      params: widget.params,
      timestamp: DateTime.now(),
      asymmetryReport: peakAsymmetry,
    );

    repo.saveLog(log);
  }

  String get _counterText {
    final template = _currentTemplate;
    if (template.tracksTime) {
      final remaining =
          ((1.0 - _controller!.value) * template.baseDurationMs / 1000)
              .round();
      return '${remaining}s';
    } else {
      return '$_repCount rep';
    }
  }

  @override
  Widget build(BuildContext context) {
    final template = _currentTemplate;
    final t = _controller!.value;

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, _) {
        final frontPose = template.frontPose(t, widget.params);
        final sidePose = template.sidePose(t, widget.params);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          template.runtimeType.toString().replaceAll('Template', ''),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _counterText,
                          style: const TextStyle(
                            color: Color(0xFF3B82F6),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${_exerciseIndex + 1}/${widget.exercises.length}',
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: ClipRect(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: SkeletonPainter(
                          pose: frontPose,
                          view: SkeletonView.front,
                        ),
                      ),
                    ),
                  ),
                  Container(width: 1, color: Colors.white12),
                  Expanded(
                    child: ClipRect(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: SkeletonPainter(
                          pose: sidePose,
                          view: SkeletonView.side,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SizedBox(
                height: 48,
                child: NarrativePanel(
                  template: template,
                  params: widget.params,
                  t: t,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded),
                    iconSize: 32,
                    color: Colors.white38,
                    onPressed:
                        _exerciseIndex > 0 ? _previousExercise : null,
                  ),
                  const SizedBox(width: 24),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF3B82F6),
                    ),
                    child: IconButton(
                      icon: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      iconSize: 36,
                      color: Colors.white,
                      onPressed: _togglePlayPause,
                    ),
                  ),
                  const SizedBox(width: 24),
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded),
                    iconSize: 32,
                    color: _exerciseIndex < widget.exercises.length - 1
                        ? Colors.white38
                        : Colors.white12,
                    onPressed: _exerciseIndex < widget.exercises.length - 1
                        ? _nextExercise
                        : null,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
