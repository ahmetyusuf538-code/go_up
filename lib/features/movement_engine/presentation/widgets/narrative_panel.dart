import 'package:flutter/material.dart';
import '../../domain/movement_template.dart';
import '../../domain/models/movement_params.dart';
import '../narrative_text.dart';

class NarrativePanel extends StatelessWidget {
  final MovementTemplate template;
  final MovementParams params;
  final double t;

  const NarrativePanel({
    super.key,
    required this.template,
    required this.params,
    required this.t,
  });

  String? get _text {
    final phase = template.phase(t);
    final key = template.narrativeKey(phase, params);
    if (key.isEmpty) return null;
    return narrativeText[key];
  }

  @override
  Widget build(BuildContext context) {
    final currentText = _text;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: currentText != null
          ? Text(
              currentText,
              key: ValueKey(currentText),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            )
          : const SizedBox.shrink(),
    );
  }
}
