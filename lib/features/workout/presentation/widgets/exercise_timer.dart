import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExerciseTimer extends StatefulWidget {
  final int durationSeconds;
  final VoidCallback onCompleted;

  const ExerciseTimer({super.key, required this.durationSeconds, required this.onCompleted});

  @override
  State<ExerciseTimer> createState() => _ExerciseTimerState();
}

class _ExerciseTimerState extends State<ExerciseTimer> with WidgetsBindingObserver {
  int _remainingSeconds = 0;
  bool _isPaused = false;
  bool _isCompleted = false;
  bool _pausedByBackground = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationSeconds;
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _pauseTimer(background: true);
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedByBackground && _isPaused && !_isCompleted) {
        _resumeTimer();
      }
      _pausedByBackground = false;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 0) return;
      setState(() {
        _remainingSeconds--;
        if (_remainingSeconds <= 0) {
          _isCompleted = true;
          _timer?.cancel();
          HapticFeedback.heavyImpact();
          widget.onCompleted();
        }
      });
    });
  }

  void _togglePause() {
    if (_isCompleted) return;
    if (_isPaused) {
      _resumeTimer();
    } else {
      _pauseTimer(background: false);
    }
  }

  void _pauseTimer({required bool background}) {
    if (_isPaused || _isCompleted) return;
    setState(() => _isPaused = true);
    _pausedByBackground = background;
    _timer?.cancel();
  }

  void _resumeTimer() {
    if (!_isPaused || _isCompleted) return;
    setState(() => _isPaused = false);
    _pausedByBackground = false;
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = _isCompleted ? 1.0 : _remainingSeconds / widget.durationSeconds;

    Color color;
    if (_isCompleted) {
      color = const Color(0xFF1D9E75);
    } else if (_isPaused) {
      color = theme.colorScheme.primary.withAlpha(150);
    } else {
      color = theme.colorScheme.primary;
    }

    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return GestureDetector(
      onTap: _togglePause,
      child: SizedBox(
        width: 120,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 8,
                color: color,
                backgroundColor: color.withAlpha(40),
              ),
            ),
            if (_isCompleted)
              const Icon(Icons.check, size: 40, color: Color(0xFF1D9E75))
            else if (_isPaused)
              const Icon(Icons.play_arrow_rounded, size: 40, color: Colors.white70)
            else
              Text(
                '$minutes:$seconds',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }
}
