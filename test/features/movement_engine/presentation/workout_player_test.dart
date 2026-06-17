import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/movement_engine/templates/squat_template.dart';
import 'package:go_up/features/movement_engine/templates/plank_template.dart';
import 'package:go_up/features/movement_engine/templates/jump_template.dart';
import 'package:go_up/features/movement_engine/presentation/widgets/workout_player.dart';

void main() {
  testWidgets('shows play button on load', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer(
          exercises: [SquatTemplate()],
        ),
      ),
    ));
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
  });

  testWidgets('play/pause toggles button icon', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer(
          exercises: [SquatTemplate()],
        ),
      ),
    ));
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('next exercise button advances index', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer(
          exercises: [SquatTemplate(), PlankTemplate()],
        ),
      ),
    ));
    expect(find.text('Squat'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.skip_next_rounded));
    await tester.pump();
    expect(find.text('Plank'), findsOneWidget);
  });

  testWidgets('plank shows time counter not rep', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer(
          exercises: [PlankTemplate()],
        ),
      ),
    ));
    expect(find.textContaining('s'), findsOneWidget);
    expect(find.textContaining('rep'), findsNothing);
  });

  testWidgets('squat shows rep counter', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer(
          exercises: [SquatTemplate()],
        ),
      ),
    ));
    expect(find.textContaining('rep'), findsOneWidget);
  });

  testWidgets('loads exercise from mapper by ID', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer.fromExerciseIds(
          exerciseIds: ['ex_legs_001'],
        ),
      ),
    ));
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('plank loads from mapper', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer.fromExerciseIds(
          exerciseIds: ['ex_core_001'],
        ),
      ),
    ));
    expect(find.text('Plank'), findsOneWidget);
  });

  testWidgets('unknown ID falls back to default', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer.fromExerciseIds(
          exerciseIds: ['ex_nonexistent_999'],
        ),
      ),
    ));
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('multiple exercises load from mapper', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutPlayer.fromExerciseIds(
          exerciseIds: ['ex_legs_001', 'ex_core_001', 'ex_chest_001'],
        ),
      ),
    ));
    expect(find.text('Squat'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
  });

  test('template properties are correct', () {
    final squat = SquatTemplate();
    expect(squat.baseDurationMs, 3000);
    expect(squat.isCyclic, true);
    expect(squat.tracksTime, false);

    final plank = PlankTemplate();
    expect(plank.baseDurationMs, 30000);
    expect(plank.isCyclic, false);
    expect(plank.tracksTime, true);

    final jump = JumpTemplate();
    expect(jump.baseDurationMs, 2000);
    expect(jump.isCyclic, false);
    expect(jump.tracksTime, false);
  });
}
