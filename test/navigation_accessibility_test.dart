import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/main.dart';
import 'package:zerotonin_candidate/screens/calls_queue_screen.dart';
import 'package:zerotonin_candidate/screens/doctor_workspace_screen.dart';
import 'package:zerotonin_candidate/widgets/bottom_nav_bar.dart';
import 'package:zerotonin_candidate/widgets/doctor_workspace/recruitment_pipeline_widget.dart';
import 'package:zerotonin_candidate/widgets/doctor_workspace/workspace_tabs.dart';

void main() {
  testWidgets(
      'Bottom nav displays Doctors, Tasks, Call queue, Settings without Candidates or Call log labels',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AnsalCandidateApp());

    final navFinder = find.byType(FloatingBottomNavBar);
    expect(navFinder, findsOneWidget);

    expect(find.descendant(of: navFinder, matching: find.text('Doctors')),
        findsOneWidget);
    expect(find.descendant(of: navFinder, matching: find.text('Tasks')),
        findsOneWidget);
    expect(find.descendant(of: navFinder, matching: find.text('Call queue')),
        findsOneWidget);
    expect(find.descendant(of: navFinder, matching: find.text('Settings')),
        findsOneWidget);

    expect(find.descendant(of: navFinder, matching: find.text('Candidates')),
        findsNothing);
    expect(find.descendant(of: navFinder, matching: find.text('Call log')),
        findsNothing);

    // Exactly one Scripts button is accessible right from Doctors home tab
    expect(find.text('Scripts'), findsOneWidget);

    // Tapping Scripts opens Recruiter Scripts and pops back
    await tester.tap(find.text('Scripts'));
    await tester.pumpAndSettle();
    expect(find.text('Recruiter Scripts'), findsOneWidget);
    expect(find.text('Hospital HR call script'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingBottomNavBar), findsOneWidget);
  });

  testWidgets(
      'Call queue tab excludes Hospital HR calling while preserving hospital info in job details',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AnsalCandidateApp());

    // Navigate to Call queue bottom tab
    await tester.tap(find.descendant(
        of: find.byType(FloatingBottomNavBar),
        matching: find.text('Call queue')));
    await tester.pumpAndSettle();

    expect(find.byType(CallsQueueScreen), findsOneWidget);
    expect(find.text('Doctor call queue'), findsOneWidget);
    expect(find.text('Hospital HR calls'), findsNothing);
    expect(find.text('Hospital HR outreach'), findsNothing);

    // Still only one Scripts button on this tab
    expect(find.text('Scripts'), findsOneWidget);

    // Navigate back to Doctors tab and open Dr. Ananya Menon -> Associated Job details
    await tester.tap(find.descendant(
        of: find.byType(FloatingBottomNavBar), matching: find.text('Doctors')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dr. Ananya Menon'));
    await tester.pumpAndSettle();

    // Open Applications tab and view Associated Job details to verify hospital info preserved
    final workspaceScrollable = find
        .descendant(
            of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.byType(WorkspaceTabs),
      200,
      scrollable: workspaceScrollable,
    );
    await tester.tap(find.descendant(
        of: find.byType(WorkspaceTabs), matching: find.text('Applications')));
    await tester.pumpAndSettle();
    expect(find.byType(RecruitmentPipelineWidget), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Associated Workspace').first,
      200,
      scrollable: workspaceScrollable,
    );
    await tester.tap(find.text('Associated Workspace').first);
    await tester.pumpAndSettle();

    expect(find.text('Hospital HR Lead'), findsOneWidget);
    expect(find.text('Priya · HR Manager'), findsOneWidget);
  });

  testWidgets(
      'Doctor Workspace Applications tab selection matches active tab without duplicate Scripts button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AnsalCandidateApp());

    await tester.tap(find.text('Dr. Ananya Menon'));
    await tester.pumpAndSettle();

    expect(find.byType(DoctorWorkspaceScreen), findsOneWidget);
    expect(find.text('Scripts'), findsOneWidget);

    final workspaceScrollable = find
        .descendant(
            of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(
      find.byType(WorkspaceTabs),
      200,
      scrollable: workspaceScrollable,
    );

    // WorkspaceTabs displays all 4 tabs: Doctor Overview, Jobs, Applications, Activity
    final tabsFinder = find.byType(WorkspaceTabs);
    expect(
        find.descendant(
            of: tabsFinder, matching: find.text('Doctor Overview')),
        findsOneWidget);
    expect(find.descendant(of: tabsFinder, matching: find.text('Jobs')),
        findsOneWidget);
    expect(
        find.descendant(of: tabsFinder, matching: find.text('Applications')),
        findsOneWidget);
    expect(find.descendant(of: tabsFinder, matching: find.text('Activity')),
        findsOneWidget);

    // Tapping Applications tab switches to Applications and moves underline highlight from Overview
    await tester.tap(
        find.descendant(of: tabsFinder, matching: find.text('Applications')));
    await tester.pumpAndSettle();

    final overviewText = tester.widget<Text>(find.descendant(
        of: tabsFinder, matching: find.text('Doctor Overview')));
    final appsText = tester.widget<Text>(
        find.descendant(of: tabsFinder, matching: find.text('Applications')));

    expect(overviewText.style?.fontWeight, FontWeight.w600);
    expect(appsText.style?.fontWeight, FontWeight.w800);
    expect(find.byType(RecruitmentPipelineWidget), findsOneWidget);
  });

  testWidgets(
      'Opening Scripts during active call and returning preserves unsaved call notes, checks, and outcome',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AnsalCandidateApp());

    // Enter call for Dr. Ananya Menon directly from roster Call button
    await tester.tap(find.text('Call').first);
    await tester.pumpAndSettle();

    // Only one Scripts button present on screen
    expect(find.text('Scripts'), findsOneWidget);

    // Record unsaved call state: checklist item, notes, outcome
    await tester.tap(find.text('Is this a convenient time to speak?'));
    await tester.pump();

    await tester.enterText(
        find.byType(TextField), 'Doctor prefers evening Kochi shifts.');
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Connected'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Connected'));
    await tester.pump();

    expect(find.text('1 / 5 covered'), findsOneWidget);

    // Open Scripts -> Doctor Call Script -> back -> back
    await tester.tap(find.text('Scripts'));
    await tester.pumpAndSettle();
    expect(find.text('Recruiter Scripts'), findsOneWidget);

    await tester.tap(find.text('Doctor Call Script'));
    await tester.pumpAndSettle();
    expect(find.text('Script Questions'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Verify all unsaved call state remained intact
    expect(find.text('Doctor prefers evening Kochi shifts.'), findsOneWidget);
    expect(find.text('1 / 5 covered'), findsOneWidget);
    final connectedChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Connected'),
    );
    expect(connectedChip.selected, true);
  });
}
