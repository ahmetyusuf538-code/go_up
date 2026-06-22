import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/features/home/presentation/screens/home_screen.dart';
import 'package:go_up/features/home/presentation/viewmodels/home_providers.dart';
import 'package:go_up/features/program_generation/domain/models/program.dart';
import 'package:go_up/features/program_generation/domain/models/program_day.dart';
import 'package:go_up/features/program_generation/presentation/viewmodels/program_notifier.dart';

void main() {
  testWidgets('active program card shows real completion ratio', (tester) async {
    final program = Program(
      id: 1,
      name: 'Test Program',
      weeksDuration: 4,
      daysPerWeek: 3,
      days: [
        _day(id: 1, dayNumber: 1),
        _day(id: 2, dayNumber: 2),
        _day(id: 3, dayNumber: 3),
        _day(id: 4, dayNumber: 4),
        _day(id: 5, dayNumber: 5),
      ],
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProfileProvider.overrideWith((ref) async => null),
          activeProgramProvider.overrideWith((ref) async => program),
          programCompletionProvider.overrideWith((ref, id) async => (
                completed: 2,
                planned: 5,
                ratio: 0.4,
                isComplete: false,
                isExpired: false,
              )),
        ],
        child: const MaterialApp(home: Scaffold(body: HomeScreen())),
      ),
    );

    await tester.pumpAndSettle();

    final progressIndicator = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progressIndicator.value, 0.4);
  });
}

ProgramDay _day({required int id, required int dayNumber}) {
  return ProgramDay(
    id: id,
    programId: 1,
    dayNumber: dayNumber,
    focus: 'Focus',
    isRestDay: false,
    exercises: const [],
  );
}
