import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/taskflow_app.dart';

void main() {
  testWidgets(
    'HomeScreen supports adding, completing, and swipe-deleting tasks with dynamic progress',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: TaskFlowApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Initial progress from sample tasks: 2 of 5 completed (40%).
      expect(find.text("Today's Progress"), findsOneWidget);
      expect(find.text('2 of 5 tasks done'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);

      // Tapping an incomplete task marks it complete and updates progress.
      await tester.tap(find.text('30-minute afternoon walk'));
      await tester.pumpAndSettle();

      expect(find.text('3 of 5 tasks done'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);

      // Tapping New Task opens the bottom sheet; saving empty shows validation.
      await tester.tap(find.text('New Task'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a task title'), findsOneWidget);

      // Enter a valid title and tap Save to add the task.
      await tester.enterText(find.byType(TextField).first, 'Read Flutter docs');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Read Flutter docs'), findsOneWidget);
      expect(find.text('3 of 6 tasks done'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      // Swipe left on a completed task to delete it and verify dynamic progress.
      await tester.scrollUntilVisible(
        find.text('30-minute afternoon walk'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.text('30-minute afternoon walk'),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('30-minute afternoon walk'), findsNothing);
      await tester.scrollUntilVisible(
        find.text("Today's Progress"),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('2 of 5 tasks done'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
    },
  );
}
