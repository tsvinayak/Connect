import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../state/app_state.dart';

class CandidateStepper extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const CandidateStepper({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final callsCount = state.calls.where((c) => c.doctorId == doctor.id).length;
    final associated = state.associatedFor(doctor.id);
    final tasksCount =
        state.tasks.where((t) => t.doctorId == doctor.id && !t.done).length;

    final step1 = true;
    final step2 = callsCount > 0 || state.isInCall;
    final step3 = associated.isNotEmpty || state.activeWorkspaceTab == 'Jobs';
    final step4 = associated.any((a) => a.stage == 'Applied') ||
        state.selectedJob != null;
    final step5 = tasksCount > 0;

    final steps = [
      {'num': '1', 'title': 'Triage', 'done': step1, 'current': !step2},
      {
        'num': '2',
        'title': 'Call Prep',
        'done': step2,
        'current': state.isInCall
      },
      {
        'num': '3',
        'title': 'Job Match',
        'done': step3,
        'current': state.activeWorkspaceTab == 'Jobs'
      },
      {
        'num': '4',
        'title': 'Placement',
        'done': step4,
        'current': state.selectedJob != null
      },
      {'num': '5', 'title': 'Follow-up', 'done': step5, 'current': false},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(steps.length * 2 - 1, (i) {
            if (i.isOdd) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('→', style: TextStyle(color: Color(0xFFC0D1C8))),
              );
            }
            final step = steps[i ~/ 2];
            final isDone = step['done'] as bool;
            final isCurrent = step['current'] as bool;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone
                        ? AppTheme.primary
                        : isCurrent
                            ? const Color(0xFFE5F6F2)
                            : Colors.transparent,
                    border: Border.all(
                      color: isDone
                          ? AppTheme.primary
                          : isCurrent
                              ? AppTheme.primaryAccent
                              : const Color(0xFFCBD7D0),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      step['num'] as String,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isDone
                            ? Colors.white
                            : isCurrent
                                ? AppTheme.primaryAccent
                                : AppTheme.textMuted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  step['title'] as String,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        isDone || isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: isDone
                        ? AppTheme.primary
                        : isCurrent
                            ? AppTheme.primaryAccent
                            : AppTheme.textMuted,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
