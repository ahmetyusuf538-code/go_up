import 'package:flutter/material.dart';

class ExerciseVisualWidget extends StatelessWidget {
  final String exerciseName;
  final String exerciseId;
  final double height;

  const ExerciseVisualWidget({
    super.key,
    required this.exerciseName,
    required this.exerciseId,
    this.height = 200,
  });

  static const _groupConfig = {
    'legs':     { 'icon': Icons.fitness_center, 'color': Color(0xFFE53935), 'label': 'Bacak' },
    'chest':    { 'icon': Icons.fitness_center, 'color': Color(0xFF1E88E5), 'label': 'Gogus' },
    'back':     { 'icon': Icons.fitness_center, 'color': Color(0xFF8E24AA), 'label': 'Sirt' },
    'shoulder': { 'icon': Icons.fitness_center, 'color': Color(0xFFFB8C00), 'label': 'Omuz' },
    'arms':     { 'icon': Icons.fitness_center, 'color': Color(0xFF43A047), 'label': 'Kol' },
    'core':     { 'icon': Icons.fitness_center, 'color': Color(0xFFFF6F00), 'label': 'Karin' },
    'fullbody': { 'icon': Icons.fitness_center, 'color': Color(0xFF00897B), 'label': 'Tum Vucut' },
    'mobility': { 'icon': Icons.self_improvement, 'color': Color(0xFF5C6BC0), 'label': 'Esneme' },
  };

  Map<String, dynamic> get _config {
    final group = exerciseId.contains('_')
        ? exerciseId.split('_')[1]
        : 'fullbody';
    return _groupConfig[group] ?? _groupConfig['fullbody']!;
  }

  @override
  Widget build(BuildContext context) {
    final config = _config;
    final color = config['color'] as Color;
    final icon = config['icon'] as IconData;
    final label = config['label'] as String;

    return Container(
      height: height,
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
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 16),
                Text(
                  exerciseName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  icon,
                  size: 36,
                  color: color.withAlpha(180),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
