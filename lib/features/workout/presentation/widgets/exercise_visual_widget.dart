import 'dart:async';
import 'package:flutter/material.dart';
import 'exercise_metadata.dart';

class ExerciseVisualWidget extends StatefulWidget {
  final String exerciseName;
  final String exerciseId;
  final double height;

  const ExerciseVisualWidget({
    super.key,
    required this.exerciseName,
    required this.exerciseId,
    this.height = 200,
  });

  @override
  State<ExerciseVisualWidget> createState() => _ExerciseVisualWidgetState();
}

class _ExerciseVisualWidgetState extends State<ExerciseVisualWidget> {
  Timer? _timer;
  late int _remainingSeconds;
  late final ExerciseMetadata _meta;

  static const _groupConfig = {
    'legs':     {'icon': Icons.fitness_center, 'color': Color(0xFFE53935), 'label': 'Bacak'},
    'chest':    {'icon': Icons.fitness_center, 'color': Color(0xFF1E88E5), 'label': 'Gogus'},
    'back':     {'icon': Icons.fitness_center, 'color': Color(0xFF8E24AA), 'label': 'Sirt'},
    'shoulder': {'icon': Icons.fitness_center, 'color': Color(0xFFFB8C00), 'label': 'Omuz'},
    'arms':     {'icon': Icons.fitness_center, 'color': Color(0xFF43A047), 'label': 'Kol'},
    'core':     {'icon': Icons.fitness_center, 'color': Color(0xFFFF6F00), 'label': 'Karin'},
    'fullbody': {'icon': Icons.fitness_center, 'color': Color(0xFF00897B), 'label': 'Tum Vucut'},
    'mobility': {'icon': Icons.self_improvement, 'color': Color(0xFF5C6BC0), 'label': 'Esneme'},
  };

  static const _equipmentIcons = {
    'Vucut Agirligi': Icons.accessibility_new,
    'Dambil': Icons.fitness_center,
    'Bar': Icons.fitness_center,
    'Makine': Icons.precision_manufacturing,
    'Bant': Icons.straighten,
    'Mat': Icons.space_dashboard,
    'Ip': Icons.cable,
    'Kettlebell': Icons.fitness_center,
  };

  Map<String, dynamic> get _config {
    final group = widget.exerciseId.contains('_') ? widget.exerciseId.split('_')[1] : 'fullbody';
    return _groupConfig[group] ?? _groupConfig['fullbody']!;
  }

  IconData get _equipmentIcon {
    return _equipmentIcons[_meta.equipment] ?? Icons.fitness_center;
  }

  @override
  void initState() {
    super.initState();
    _meta = ExerciseMetadataDatabase.getMetadata(widget.exerciseId)!;
    if (_meta.isTimed) {
      _remainingSeconds = _meta.defaultDurationSeconds!;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _timer?.cancel();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _config;
    final color = config['color'] as Color;
    final icon = config['icon'] as IconData;
    final label = config['label'] as String;

    final timeText = _meta.isTimed
        ? '${_remainingSeconds}s'
        : '${_meta.defaultSets}x${_meta.defaultReps}';

    return Container(
      height: widget.height,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withAlpha(80),
            color.withAlpha(25),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withAlpha(100),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(50),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              icon,
              size: 120,
              color: color.withAlpha(40),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withAlpha(80),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(3, (index) {
                        return Icon(
                          index < _meta.difficulty ? Icons.bolt : Icons.bolt_outlined,
                          size: 16,
                          color: index < _meta.difficulty
                              ? Colors.amber.withAlpha(230)
                              : Colors.white24,
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  widget.exerciseName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _meta.isTimed ? Icons.timer : Icons.repeat,
                            size: 14,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            timeText,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _equipmentIcon,
                            size: 14,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _meta.equipment,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
