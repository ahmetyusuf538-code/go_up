import 'package:flutter/material.dart';
import '../../data/models/exercise_log.dart';

class PerformanceChartPainter extends CustomPainter {
  final List<ExerciseLog> logs;
  final Color lineColor;

  PerformanceChartPainter({required this.logs, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (logs.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final innerDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final double stepX = size.width / (logs.length > 1 ? logs.length - 1 : 1);

    final List<Offset> points = [];
    for (int i = 0; i < logs.length; i++) {
      final double x = i * stepX;
      final double normalizedScore =
          (logs[i].performanceScore / 100.0).clamp(0.0, 1.0);
      final double y =
          size.height - (normalizedScore * (size.height - 12));
      points.add(Offset(x, y));
    }

    final path = Path();
    if (points.length == 1) {
      path.moveTo(points[0].dx, points[0].dy);
      canvas.drawCircle(points[0], 4, dotPaint);
      return;
    }

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      final p0 = points[i - 1];
      final p1 = points[i];
      final controlX = (p0.dx + p1.dx) / 2;
      path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }
    canvas.drawPath(path, paint);

    for (final point in points) {
      canvas.drawCircle(point, 5.0, dotPaint);
      canvas.drawCircle(point, 2.5, innerDotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PerformanceChartPainter oldDelegate) {
    return oldDelegate.logs != logs || oldDelegate.lineColor != lineColor;
  }
}
