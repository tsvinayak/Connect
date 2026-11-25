import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/screens/script_details_screen.dart';
import 'package:zerotonin_candidate/models/doctor.dart';

void main() {
  const testScript = ScriptItemModel(
    id: 'test_script',
    title: 'Doctor Call Script',
    section: 'Default Scripts',
    version: 'v1.2',
    description: 'Test script description for qualification',
    dialogue: 'Hello Dr. {{doctorName}}, I am {{associateName}} from recruitment.',
    questions: [
      'Is this a convenient time to speak with Dr. {{doctorName}}?',
      'Confirm current clinical role in {{specialty}} and hospital attachment',
      'Discuss preferred Kerala district location and work schedule',
      'Review relevant {{specialty}} vacancies and applications',
      'Agree on the next step and follow-up with {{associateName}}',
    ],
  );

  testWidgets('ScriptDetailsScreen displays title, version, and numbered questions in order',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ScriptDetailsScreen(
          script: testScript,
        ),
      ),
    );

    // 1. Title and Version displayed
    expect(find.text('Doctor Call Script'), findsOneWidget);
    expect(find.text('v1.2'), findsOneWidget);

    // 2. Unresolved placeholders preserved when matching data is not supplied
    expect(find.text('Is this a convenient time to speak with Dr. {{doctorName}}?'), findsOneWidget);
    expect(find.text('Confirm current clinical role in {{specialty}} and hospital attachment'), findsOneWidget);
    expect(find.text('Agree on the next step and follow-up with {{associateName}}'), findsOneWidget);

    // 3. Question numbers 1 to 5 displayed in order
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(
              'Agree on the next step and follow-up with {{associateName}}'),
          matching: find.byType(Row),
        ),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ScriptDetailsScreen resolves placeholders when matching data is provided',
      (WidgetTester tester) async {
    final doctor = Doctor(
      id: 'd1',
      name: 'Dr. Ananya Menon',
      specialty: 'General Medicine',
      place: 'Kochi, Kerala',
      initials: 'AM',
      owner: 'You',
      plus: true,
      verified: true,
      next: 'Next step',
      due: 'Due today',
      intent: 'Actively looking',
      experience: '6 years',
      preference: 'Kochi',
      candidate: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ScriptDetailsScreen(
          script: testScript,
          doctor: doctor,
          associateName: 'Gokul V.',
        ),
      ),
    );

    // {{doctorName}} resolved to 'Dr. Ananya Menon'
    expect(
        find.text('Is this a convenient time to speak with Dr. Dr. Ananya Menon?'),
        findsNothing); // check proper replacement
    expect(
        find.text('Is this a convenient time to speak with Dr. Ananya Menon?'),
        findsOneWidget);

    // {{specialty}} resolved to 'General Medicine'
    expect(
        find.text('Confirm current clinical role in General Medicine and hospital attachment'),
        findsOneWidget);

    // {{associateName}} resolved to 'Gokul V.'
    expect(
        find.text('Agree on the next step and follow-up with Gokul V.'),
        findsOneWidget);
  });

  testWidgets('ScriptDetailsScreen Back button pops the screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ScriptDetailsScreen(script: testScript),
                ),
              );
            },
            child: const Text('Open Script'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Script'));
    await tester.pumpAndSettle();

    expect(find.text('Doctor Call Script'), findsOneWidget);

    // Tap back button
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();

    expect(find.text('Open Script'), findsOneWidget);
  });
}
