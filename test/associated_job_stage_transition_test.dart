import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/models/associated_job.dart';
import 'package:zerotonin_candidate/models/doctor.dart';
import 'package:zerotonin_candidate/models/job.dart';
import 'package:zerotonin_candidate/screens/associated_job_workspace_screen.dart';
import 'package:zerotonin_candidate/state/app_state.dart';

void main() {
  Widget buildWorkspace({
    required Doctor doctor,
    required Job job,
    required AppState state,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AssociatedJobWorkspaceScreen(
          doctor: doctor,
          job: job,
          state: state,
        ),
      ),
    );
  }

  Future<void> scrollToStageSection(WidgetTester tester) async {
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Transition Stage (Permitted Actions):'),
      250,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapStageChipAndScroll(WidgetTester tester, String stage) async {
    final chip = find.widgetWithText(ActionChip, stage);
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pump();
  }

  group('AssociatedJobWorkspaceScreen Stage Transition Confirmation', () {
    testWidgets(
        'shows confirmation with current and selected stage, Cancel preserves existing stage, Continue updates stage and progression UI',
        (WidgetTester tester) async {
      final state = AppState();
      final doc = state.doctors.firstWhere((d) => d.id == 'd1');
      final job = state.jobs.firstWhere((j) => j.id == 'j2');
      final AssociatedJob assoc =
          state.associatedFor(doc.id).firstWhere((a) => a.jobId == job.id);
      expect(assoc.stage, 'Applied');
      expect(assoc.official, 'NEW');

      await tester.pumpWidget(buildWorkspace(doctor: doc, job: job, state: state));
      await scrollToStageSection(tester);

      // Tapping a different stage opens confirmation dialog with both stages
      await tapStageChipAndScroll(tester, 'Interview scheduled');
      await tester.pumpAndSettle();

      expect(find.text('Confirm Stage Transition'), findsOneWidget);
      expect(find.text('Current stage: Applied'), findsOneWidget);
      expect(find.text('Selected stage: Interview scheduled'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // Cancel leaves stage unchanged
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(assoc.stage, 'Applied');
      expect(find.text('Confirm Stage Transition'), findsNothing);

      // Re-open confirmation and tap Continue -> invokes _handleStageTransition
      await tapStageChipAndScroll(tester, 'Interview scheduled');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(assoc.stage, 'Interview scheduled');
      expect(assoc.official, 'NEW');
      expect(
        find.text('Stage updated to Interview scheduled (Tracking-only).'),
        findsOneWidget,
      );

      // Header badge inside Stage Tracking & Progression reflects updated stage
      final stageHeaderRow = find.ancestor(
        of: find.text('Stage Tracking & Progression'),
        matching: find.byType(Row),
      );
      expect(
        find.descendant(
          of: stageHeaderRow,
          matching: find.text('Interview scheduled'),
        ),
        findsOneWidget,
      );

      // Progression strip displays checkmarks for prior stages
      expect(find.byIcon(Icons.check), findsWidgets);
    });

    testWidgets(
        'preserves Shortlisted confirmation, Joined confirmation, and Dropped reason workflows',
        (WidgetTester tester) async {
      final state = AppState();
      final doc = state.doctors.firstWhere((d) => d.id == 'd1');
      final job = state.jobs.firstWhere((j) => j.id == 'j2');
      final assoc =
          state.associatedFor(doc.id).firstWhere((a) => a.jobId == job.id);

      await tester.pumpWidget(buildWorkspace(doctor: doc, job: job, state: state));
      await scrollToStageSection(tester);

      // Shortlisted: Confirm Stage Transition -> Continue -> Shortlist Candidate? -> Confirm Shortlist
      await tapStageChipAndScroll(tester, 'Shortlisted');
      await tester.pumpAndSettle();
      expect(find.text('Current stage: Applied'), findsOneWidget);
      expect(find.text('Selected stage: Shortlisted'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Shortlist Candidate?'), findsOneWidget);

      await tester.tap(find.text('Confirm Shortlist'));
      await tester.pumpAndSettle();
      expect(assoc.stage, 'Shortlisted');
      expect(assoc.official, 'SHORTLISTED');

      // Joined (eligible from Shortlisted): Continue -> Confirm Placement -> Confirm Joined
      await tapStageChipAndScroll(tester, 'Joined');
      await tester.pumpAndSettle();
      expect(find.text('Current stage: Shortlisted'), findsOneWidget);
      expect(find.text('Selected stage: Joined'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Placement'), findsOneWidget);

      await tester.tap(find.text('Confirm Joined'));
      await tester.pumpAndSettle();
      expect(assoc.stage, 'Joined');
      expect(assoc.official, 'JOINED');

      // Dropped on d2 / j3 preserves mandatory drop reason flow
      final d2 = state.doctors.firstWhere((d) => d.id == 'd2');
      final j3 = state.jobs.firstWhere((j) => j.id == 'j3');
      final assoc2 =
          state.associatedFor(d2.id).firstWhere((a) => a.jobId == j3.id);
      final initialStage2 = assoc2.stage;

      await tester.pumpWidget(buildWorkspace(doctor: d2, job: j3, state: state));
      await scrollToStageSection(tester);

      await tapStageChipAndScroll(tester, 'Dropped');
      await tester.pumpAndSettle();
      expect(find.text('Current stage: $initialStage2'), findsOneWidget);
      expect(find.text('Selected stage: Dropped'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Capture Drop Reason'), findsOneWidget);

      await tester.tap(find.text('Drop Application'));
      await tester.pumpAndSettle();
      expect(assoc2.stage, 'Dropped');
      expect(assoc2.official, 'DROPPED');
      expect(assoc2.dropReason, isNotNull);
    });

    testWidgets(
        'prevents invalid transitions (Joined prerequisite and DNC doctor) and shows meaningful rejection feedback',
        (WidgetTester tester) async {
      final state = AppState();
      final d3 = state.doctors.firstWhere((d) => d.id == 'd3');
      final j4 = state.jobs.firstWhere((j) => j.id == 'j4');
      final assocInterested =
          state.associatedFor(d3.id).firstWhere((a) => a.jobId == j4.id);
      expect(assocInterested.stage, 'Interested');

      await tester.pumpWidget(buildWorkspace(doctor: d3, job: j4, state: state));
      await scrollToStageSection(tester);

      // Joined from Interested shows confirmation, Continue triggers Prerequisites Not Met warning
      await tapStageChipAndScroll(tester, 'Joined');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Prerequisites Not Met'), findsOneWidget);
      await tester.tap(find.text('Understood'));
      await tester.pumpAndSettle();
      expect(assocInterested.stage, 'Interested');

      // DNC doctor cannot transition to non-Dropped stage
      final d1 = state.doctors.firstWhere((d) => d.id == 'd1');
      final j2 = state.jobs.firstWhere((j) => j.id == 'j2');
      d1.dnc = true;
      final assocD1 =
          state.associatedFor(d1.id).firstWhere((a) => a.jobId == j2.id);

      await tester.pumpWidget(buildWorkspace(doctor: d1, job: j2, state: state));
      await scrollToStageSection(tester);

      await tapStageChipAndScroll(tester, 'Offer made');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(assocD1.stage, 'Applied');
      expect(find.textContaining('Do Not Contact (DNC)'), findsOneWidget);

      // DNC doctor can still transition to Dropped with reason
      await tapStageChipAndScroll(tester, 'Dropped');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Capture Drop Reason'), findsOneWidget);
      await tester.tap(find.text('Drop Application'));
      await tester.pumpAndSettle();
      expect(assocD1.stage, 'Dropped');
    });

    testWidgets(
        'prevents accidental duplicate submissions while transition dialog is active',
        (WidgetTester tester) async {
      final state = AppState();
      final doc = state.doctors.firstWhere((d) => d.id == 'd1');
      final job = state.jobs.firstWhere((j) => j.id == 'j2');
      final assoc =
          state.associatedFor(doc.id).firstWhere((a) => a.jobId == job.id);

      await tester.pumpWidget(buildWorkspace(doctor: doc, job: job, state: state));
      await scrollToStageSection(tester);

      await tapStageChipAndScroll(tester, 'Interview scheduled');
      await tester.pump();

      // Stage action chips are disabled while transition is in flight
      final otherChip = tester.widget<ActionChip>(
        find.widgetWithText(ActionChip, 'Offer made'),
      );
      expect(otherChip.onPressed, isNull);

      await tester.pumpAndSettle();

      // Double tapping Continue in the same frame sequence only pops/applies once
      final continueBtn = find.text('Continue');
      await tester.tap(continueBtn);
      await tester.tap(continueBtn, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(assoc.stage, 'Interview scheduled');
      expect(find.text('Confirm Stage Transition'), findsNothing);
    });
  });
}
