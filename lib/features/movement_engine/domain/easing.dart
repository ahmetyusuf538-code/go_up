import 'dart:math';

double cubicEaseInOut(double t) =>
    t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3).toDouble() / 2;

double cubicEaseOut(double t) => 1 - pow(1 - t, 3).toDouble();

double cubicEaseIn(double t) => t * t * t;

double sinusoidal(double t) => sin(t * pi);

double linear(double t) => t;
