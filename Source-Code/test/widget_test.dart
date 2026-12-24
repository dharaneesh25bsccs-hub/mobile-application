import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mindful_minutes/app.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MindfulMinutes shows picker and bottom navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MindfulMinutesApp());
    await tester.pumpAndSettle();

    expect(find.text('MindfulMinutes'), findsOneWidget);
    expect(find.text('How much time do you have?'), findsOneWidget);
    expect(find.text('How are you feeling?'), findsOneWidget);
    expect(find.text('Start session'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
  });

  testWidgets('duration and mood selection update the session summary',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MindfulMinutesApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('3 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🎯 Focused'));
    await tester.pumpAndSettle();

    expect(find.text('🎯 Focused pause'), findsOneWidget);
    expect(find.text('3 minutes • gentle, no pressure'), findsOneWidget);
  });

  testWidgets('bottom nav switches between Progress and Reminders',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MindfulMinutesApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('Total minutes'), findsOneWidget);
    expect(find.text('Sessions'), findsWidgets);

    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('Gentle reminders'), findsOneWidget);
    expect(find.text('Add reminder time'), findsOneWidget);
  });
}
