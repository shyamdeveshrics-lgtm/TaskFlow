import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:taskflow/features/home/presentation/screens/home_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'TaskFlowApp shows LoginScreen when user is signed out',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
          child: const TaskFlowApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome to TaskFlow'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
    },
  );

  testWidgets(
    'HomeScreen supports adding with description/priority, editing, completing, and deleting tasks',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial progress from sample tasks: 2 of 5 completed (40%).
      expect(find.text("Today's Progress"), findsOneWidget);
      expect(find.text('2 of 5 tasks done'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);

      // Tapping an incomplete task marks it complete and updates progress.
      await tester.scrollUntilVisible(
        find.text('30-minute afternoon walk'),
        150,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('30-minute afternoon walk'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('3 of 5 tasks done'),
        -150,
      );
      await tester.pumpAndSettle();
      expect(find.text('3 of 5 tasks done'), findsOneWidget);
      expect(find.text('60%'), findsOneWidget);

      // Tapping New Task opens the bottom sheet; saving empty shows validation.
      await tester.tap(find.text('New Task'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter a task title'), findsOneWidget);

      // Enter a title, optional description, and select High priority.
      await tester.enterText(find.byType(TextField).at(0), 'Read Flutter docs');
      await tester.enterText(
        find.byType(TextField).at(1),
        'Review Riverpod 3 providers',
      );
      await tester.tap(find.text('High'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Read Flutter docs'), findsOneWidget);
      expect(find.text('Review Riverpod 3 providers'), findsOneWidget);
      expect(find.text('3 of 6 tasks done'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      // Edit the newly added task's title and description.
      await tester.tap(find.byTooltip('Edit task').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).at(0),
        'Read Flutter & Firebase docs',
      );
      await tester.enterText(
        find.byType(TextField).at(1),
        'Cover Auth and Firestore rules',
      );
      await tester.tap(find.text('Update Task'));
      await tester.pumpAndSettle();

      expect(find.text('Read Flutter & Firebase docs'), findsOneWidget);
      expect(find.text('Cover Auth and Firestore rules'), findsOneWidget);

      // Swipe left on a completed task to delete it and verify dynamic progress.
      await tester.scrollUntilVisible(
        find.text('30-minute afternoon walk'),
        200,
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.text('30-minute afternoon walk'),
        const Offset(-500, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('30-minute afternoon walk'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('2 of 5 tasks done'),
        -200,
      );
      await tester.pumpAndSettle();
      expect(find.text('2 of 5 tasks done'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
    },
  );

  testWidgets(
    'Upcoming and Settings tabs display scheduled tasks and working settings controls',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
          child: const TaskFlowApp(firebaseConfigured: false),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Upcoming tab.
      await tester.tap(find.text('Upcoming'));
      await tester.pumpAndSettle();
      expect(find.text('Scheduled by Date'), findsOneWidget);
      expect(find.text('Pending Anytime (3)'), findsOneWidget);

      // Switch to Settings tab.
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Local Device Mode'), findsOneWidget);
      expect(find.text('Show completed tasks'), findsOneWidget);
      expect(find.text('Clear completed tasks'), findsOneWidget);
      expect(find.text('Restore sample tasks'), findsOneWidget);
    },
  );
}
