import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/state/app_state.dart';
import 'package:zerotonin_candidate/widgets/doctor_workspace/sticky_action_bar.dart';

void main() {
  testWidgets(
      'StickyActionBar renders three equal-width buttons (Call, WhatsApp, Add Task) on 360px screen and preserves all actions',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = AppState();
    final doctor = state.doctors.firstWhere((d) => !d.dnc);
    state.selectDoctor(doctor);
    var addTaskTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: StickyActionBar(
            doctor: doctor,
            state: state,
            onAddTask: () => addTaskTapped = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Call'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Add Task'), findsOneWidget);
    expect(find.text('Jobs'), findsNothing);

    final callSize = tester.getSize(find.ancestor(
      of: find.text('Call'),
      matching: find.byType(ElevatedButton),
    ));
    final whatsappSize = tester.getSize(find.ancestor(
      of: find.text('WhatsApp'),
      matching: find.byType(OutlinedButton),
    ));
    final addTaskSize = tester.getSize(find.ancestor(
      of: find.text('Add Task'),
      matching: find.byType(TextButton),
    ));

    expect(callSize.width, closeTo(whatsappSize.width, 0.5));
    expect(whatsappSize.width, closeTo(addTaskSize.width, 0.5));
    expect(callSize.height, greaterThanOrEqualTo(44));
    expect(addTaskSize.height, greaterThanOrEqualTo(44));

    // Verify Add Task action
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();
    expect(addTaskTapped, isTrue);

    // Verify WhatsApp action at 360px width (no dialog overflow)
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.text('WhatsApp Outreach'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Verify Call action
    await tester.tap(find.text('Call'));
    await tester.pumpAndSettle();
    expect(state.isInCall, isTrue);
  });
}
