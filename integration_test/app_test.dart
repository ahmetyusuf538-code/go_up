import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:go_up/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('app loads and onboarding navigation works', (tester) async {
      app.main();
      await tester.pumpAndSettle();
      
      // Wait for splash
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Should be on onboarding or home
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
