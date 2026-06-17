import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/movement_engine/domain/models/movement_params.dart';
import 'package:go_up/features/movement_engine/domain/models/movement_phase.dart';
import 'package:go_up/features/movement_engine/presentation/narrative_text.dart';
import 'package:go_up/features/movement_engine/presentation/widgets/narrative_panel.dart';
import 'package:go_up/features/movement_engine/templates/squat_template.dart';
import 'package:go_up/features/movement_engine/templates/lunge_template.dart';
import 'package:go_up/features/movement_engine/templates/push_template.dart';
import 'package:go_up/features/movement_engine/templates/plank_template.dart';
import 'package:go_up/features/movement_engine/templates/jump_template.dart';
import 'package:go_up/features/movement_engine/templates/mobility_template.dart';

void main() {
  final params = const MovementParams(intensity: 0.7, width: 0.6, depth: 0.8, asymmetry: 0.3, tempo: 1.0);
  final deepParams = const MovementParams(intensity: 0.7, width: 0.6, depth: 0.9, asymmetry: 0.3, tempo: 1.0);

  group('Narrative Keys', () {
    test('squat eccentric deep vs normal', () {
      final t = SquatTemplate();
      final normalKey = t.narrativeKey(MovementPhase.eccentric, params);
      final deepKey = t.narrativeKey(MovementPhase.eccentric, deepParams);
      expect(normalKey, isNot(equals(deepKey)));
      expect(normalKey, 'squat_eccentric_normal');
      expect(deepKey, 'squat_eccentric_deep');
    });

    test('squat hold and concentric return valid keys', () {
      final t = SquatTemplate();
      expect(t.narrativeKey(MovementPhase.hold, params), 'squat_hold');
      expect(t.narrativeKey(MovementPhase.concentric, params), 'squat_concentric');
    });

    test('squat start/end return empty', () {
      final t = SquatTemplate();
      expect(t.narrativeKey(MovementPhase.start, params), '');
      expect(t.narrativeKey(MovementPhase.end, params), '');
    });

    test('lunge returns valid keys for active phases', () {
      final t = LungeTemplate();
      expect(t.narrativeKey(MovementPhase.eccentric, params), 'lunge_eccentric');
      expect(t.narrativeKey(MovementPhase.hold, params), 'lunge_hold');
      expect(t.narrativeKey(MovementPhase.concentric, params), 'lunge_concentric');
    });

    test('push returns valid keys', () {
      final t = PushTemplate();
      expect(t.narrativeKey(MovementPhase.eccentric, params), 'push_eccentric');
      expect(t.narrativeKey(MovementPhase.concentric, params), 'push_concentric');
    });

    test('plank only has hold text', () {
      final t = PlankTemplate();
      expect(t.narrativeKey(MovementPhase.hold, params), 'plank_hold');
      expect(t.narrativeKey(MovementPhase.eccentric, params), '');
    });

    test('jump has eccentric, concentric, end', () {
      final t = JumpTemplate();
      expect(t.narrativeKey(MovementPhase.eccentric, params), 'jump_eccentric');
      expect(t.narrativeKey(MovementPhase.concentric, params), 'jump_concentric');
      expect(t.narrativeKey(MovementPhase.end, params), 'jump_end');
      expect(t.narrativeKey(MovementPhase.hold, params), '');
    });

    test('mobility returns valid keys', () {
      final t = MobilityTemplate();
      expect(t.narrativeKey(MovementPhase.eccentric, params), 'mobility_eccentric');
      expect(t.narrativeKey(MovementPhase.concentric, params), 'mobility_concentric');
    });
  });

  group('NarrativeText Map', () {
    test('all keys have non-null text', () {
      for (final entry in narrativeText.entries) {
        expect(entry.value.isNotEmpty, true,
            reason: 'Key "${entry.key}" has empty text');
      }
    });

    test('squat deep key exists', () {
      expect(narrativeText.containsKey('squat_eccentric_deep'), true);
    });
  });

  group('NarrativePanel Widget', () {
    testWidgets('shows text for valid phase', (tester) async {
      final t = SquatTemplate();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NarrativePanel(template: t, params: params, t: 0.5),
        ),
      ));
      final text = narrativeText['squat_hold']!;
      expect(find.text(text), findsOneWidget);
    });

    testWidgets('shows empty for start phase', (tester) async {
      final t = SquatTemplate();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NarrativePanel(template: t, params: params, t: 0),
        ),
      ));
      expect(find.byType(SizedBox), findsOneWidget);
    });

    testWidgets('fades between texts on phase change', (tester) async {
      final t = SquatTemplate();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NarrativePanel(template: t, params: params, t: 0.5),
        ),
      ));
      final holdText = narrativeText['squat_hold']!;
      expect(find.text(holdText), findsOneWidget);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: NarrativePanel(template: t, params: params, t: 0.75),
        ),
      ));
      await tester.pump();
      final concentricText = narrativeText['squat_concentric']!;
      expect(find.text(concentricText), findsOneWidget);
    });
  });
}
