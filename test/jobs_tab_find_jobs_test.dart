import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/main.dart';
import 'package:zerotonin_candidate/screens/associated_job_workspace_screen.dart';
import 'package:zerotonin_candidate/widgets/breadcrumbs_bar.dart';
import 'package:zerotonin_candidate/widgets/doctor_workspace/opportunity_list_section.dart';
import 'package:zerotonin_candidate/widgets/doctor_workspace/workspace_tabs.dart';

void main() {
  Future<void> openJobsTabForAnanya(WidgetTester tester) async {
    await tester.pumpWidget(const AnsalCandidateApp());
    await tester.tap(find.text('Dr. Ananya Menon'));
    await tester.pumpAndSettle();

    final workspaceScrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byType(WorkspaceTabs),
      200,
      scrollable: workspaceScrollable,
    );
    await tester.tap(
        find.descendant(of: find.byType(WorkspaceTabs), matching: find.text('Jobs')));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Jobs tab shows Associated Jobs and Find Jobs without standalone Districts button',
      (WidgetTester tester) async {
    await openJobsTabForAnanya(tester);

    final listFinder = find.byType(OpportunityListSection);
    expect(listFinder, findsOneWidget);

    // Top controls: Associated Jobs and Find Jobs only
    expect(
        find.descendant(of: listFinder, matching: find.text('Associated Jobs')),
        findsOneWidget);
    expect(find.descendant(of: listFinder, matching: find.text('Find Jobs')),
        findsOneWidget);
    expect(find.descendant(of: listFinder, matching: find.text('Districts')),
        findsNothing);
    expect(find.text('Search all jobs'), findsNothing);

    // Filters action stays hidden inside Associated Jobs mode
    expect(find.descendant(of: listFinder, matching: find.text('Filters')),
        findsNothing);

    // Selecting Find Jobs reveals Filters action and all 6 vacancies
    await tester.tap(
        find.descendant(of: listFinder, matching: find.text('Find Jobs')));
    await tester.pumpAndSettle();

    expect(find.descendant(of: listFinder, matching: find.text('Filters')),
        findsOneWidget);
    expect(find.text('6 vacancies available'), findsOneWidget);
  });

  testWidgets(
      'Find Jobs Filters sheet supports multi-district selection, search combination, clearing, and preserves state across Job Details',
      (WidgetTester tester) async {
    await openJobsTabForAnanya(tester);

    final listFinder = find.byType(OpportunityListSection);
    await tester.tap(
        find.descendant(of: listFinder, matching: find.text('Find Jobs')));
    await tester.pumpAndSettle();

    // Open Filters sheet and select multiple Kerala districts
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();

    expect(find.text('Job Filters'), findsOneWidget);
    expect(find.text('FILTER BY KERALA DISTRICTS'), findsOneWidget);

    await tester.tap(find.text('Ernakulam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thrissur'));
    await tester.pumpAndSettle();

    // Multi-selected count reflected in bottom sheet CTA (j1 in Ernakulam, j2 & j3 in Thrissur = 3)
    expect(find.text('Show 3 Vacancies'), findsOneWidget);

    await tester.tap(find.text('Show 3 Vacancies'));
    await tester.pumpAndSettle();

    // Active filter badge and removable selected district chips visible
    expect(find.text('Filters (2)'), findsOneWidget);
    expect(find.text('3 vacancies in selected districts'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Ernakulam'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Thrissur'), findsOneWidget);

    // Combine search text with selected districts: matches j2 ('Green Valley') in Thrissur
    await tester.enterText(
      find.descendant(of: listFinder, matching: find.byType(TextField)),
      'Green Valley',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 vacancy in selected districts'), findsOneWidget);
    expect(find.text('Senior Consultant — General Medicine'), findsOneWidget);

    // Open Job Details and return via breadcrumb
    final workspaceScrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(workspaceScrollable, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Associated Job (Applied)').first);
    await tester.pumpAndSettle();

    expect(find.byType(AssociatedJobWorkspaceScreen), findsOneWidget);

    // Navigate back to Doctor Workspace via breadcrumb
    await tester.tap(find.descendant(
      of: find.byType(BreadcrumbsBar),
      matching: find.text('Dr. Ananya Menon'),
    ));
    await tester.pumpAndSettle();

    // Verify navigation returned to DoctorWorkspaceScreen with preserved filters
    expect(find.byType(AssociatedJobWorkspaceScreen), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Filters (2)'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Filters (2)'), findsOneWidget);
    expect(find.text('1 vacancy in selected districts'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(
              find.descendant(of: listFinder, matching: find.byType(TextField)))
          .controller
          ?.text,
      'Green Valley',
    );
    expect(find.widgetWithText(InputChip, 'Ernakulam'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Thrissur'), findsOneWidget);

    // Scroll Clear all above StickyActionBar and tap it
    await tester.drag(
      find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Ernakulam'), findsNothing);
  });
}
