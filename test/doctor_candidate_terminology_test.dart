import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/main.dart';
import 'package:zerotonin_candidate/screens/candidates_screen.dart';
import 'package:zerotonin_candidate/screens/call_workspace_screen.dart';
import 'package:zerotonin_candidate/state/app_state.dart';
import 'package:zerotonin_candidate/widgets/breadcrumbs_bar.dart';
import 'package:zerotonin_candidate/widgets/doctor_workspace/doctor_hero_card.dart';

void main() {
  testWidgets(
      'Roster displays Doctors heading for general pool and Candidates when filtered to candidates',
      (WidgetTester tester) async {
    final state = AppState();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: state,
            builder: (_, __) => CandidatesScreen(state: state),
          ),
        ),
      ),
    );

    // General roster header and count use Doctors terminology
    expect(find.text('Doctors'), findsOneWidget);
    expect(find.text('Doctors (6)'), findsOneWidget);

    // Scroll horizontal filter bar inside CandidatesDashboardHeader so 'All candidates' is within viewport
    await tester.drag(find.byType(ListView), const Offset(-250, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All candidates'));
    await tester.pumpAndSettle();

    expect(find.text('Doctors'), findsOneWidget);
    expect(find.text('Candidates (5)'), findsOneWidget);

    // Empty state uses Doctors terminology
    await tester.enterText(find.byType(TextField), 'zzznonexistentdoctor');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('No matching doctors found'), findsOneWidget);
  });

  testWidgets(
      'DoctorHeroCard and CallWorkspaceScreen distinguish Doctor vs Candidate terminology',
      (WidgetTester tester) async {
    final state = AppState();
    final nonCandidateDoctor =
        state.doctors.firstWhere((d) => d.id == 'd4'); // candidate: false
    final candidateDoctor =
        state.doctors.firstWhere((d) => d.id == 'd1'); // candidate: true

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                DoctorHeroCard(doctor: nonCandidateDoctor, state: state),
                DoctorHeroCard(doctor: candidateDoctor, state: state),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('DOCTOR'), findsOneWidget);
    expect(find.text('CANDIDATE'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CallWorkspaceScreen(
            doctor: nonCandidateDoctor,
            state: state,
          ),
        ),
      ),
    );

    expect(find.text('Doctor workspace · Draft safely retained'), findsOneWidget);
    expect(find.text('Candidate workspace · Draft safely retained'),
        findsNothing);
    expect(find.text('No previous conversation notes on file for this doctor.'),
        findsOneWidget);
  });

  testWidgets('Breadcrumbs back label displays Doctors in DoctorWorkspace',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AnsalCandidateApp());

    final listScrollable = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Dr. Arjun Pillai'),
      200,
      scrollable: listScrollable,
    );

    // Open a non-candidate doctor (Dr. Arjun Pillai)
    await tester.tap(find.text('Dr. Arjun Pillai'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(BreadcrumbsBar),
        matching: find.text('Doctors'),
      ),
      findsOneWidget,
    );
    expect(find.text('DOCTOR'), findsOneWidget);

    final workspaceScrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text(
          'This doctor has not been associated with any vacancies yet. Match them with open roles.'),
      200,
      scrollable: workspaceScrollable,
    );
    expect(
      find.text(
          'This doctor has not been associated with any vacancies yet. Match them with open roles.'),
      findsOneWidget,
    );
  });
}
