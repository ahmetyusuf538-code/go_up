import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_up/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GoUpApp()),
    );
    // Wait for splash screen timer and navigation to complete
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    
    // Verify app loads
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
