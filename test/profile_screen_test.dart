import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/screens/profile_screen.dart';
import 'package:zerotonin_candidate/state/app_state.dart';

void main() {
  testWidgets('ProfileScreen renders header, active shift, and territory',
      (WidgetTester tester) async {
    final state = AppState();

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(state: state),
      ),
    );

    // 1. Profile header & role badge
    expect(find.text('Gokul V.'), findsOneWidget);
    expect(find.text('RECRUITER'), findsOneWidget);
    expect(find.text('GV'), findsOneWidget);
    expect(find.text('Lead Healthcare Recruiter'), findsOneWidget);
    expect(find.text('gokul.v@zerotonin.com'), findsOneWidget);
    expect(find.text('+91 98460 12345'), findsOneWidget);

    // 2. Active shift & buttons
    expect(find.text('Active Shift'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Take Break'), findsOneWidget);
    expect(find.text('End Shift'), findsOneWidget);

    // 3. Territory & Scope section
    expect(find.text('Territory & Scope'), findsOneWidget);
    expect(find.text('Kochi / Ernakulam'), findsOneWidget);
    expect(find.text('Thrissur'), findsOneWidget);
    expect(find.text('Kozhikode'), findsOneWidget);
    expect(find.text('General Medicine'), findsOneWidget);
    expect(find.text('Paediatrics'), findsOneWidget);

    // 5. Test interaction with Take Break
    await tester.tap(find.text('Take Break'));
    await tester.pump();
    expect(find.text('15-minute break started. Candidate notifications paused.'), findsOneWidget);
  });
}
