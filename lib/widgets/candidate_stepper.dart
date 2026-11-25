import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class CandidateStepper extends StatefulWidget {
  final Doctor doctor;
  final AppState state;
  final bool initiallyExpanded;

  const CandidateStepper({
    super.key,
    required this.doctor,
    required this.state,
    this.initiallyExpanded = false,
  });

  @override
  State<CandidateStepper> createState() => _CandidateStepperState();
}

class _CandidateStepperState extends State<CandidateStepper> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final callsCount =
        widget.state.calls.where((c) => c.doctorId == widget.doctor.id).length;
    final associated = widget.state.associatedFor(widget.doctor.id);
    final tasksCount = widget.state.tasks
        .where((t) => t.doctorId == widget.doctor.id && !t.done)
        .length;

    final step1 = true;
    final step2 = callsCount > 0 || widget.state.isInCall;
    final step3 =
        associated.isNotEmpty || widget.state.activeWorkspaceTab == 'Jobs';
    final step4 = associated.any((a) => a.stage == 'Applied') ||
        widget.state.selectedJob != null;
    final step5 = tasksCount > 0;

    final steps = [
      {'num': '1', 'title': 'Triage', 'done': step1, 'current': !step2},
      {
        'num': '2',
        'title': 'Call Prep',
        'done': step2,
        'current': widget.state.isInCall
      },
      {
        'num': '3',
        'title': 'Job Match',
        'done': step3,
        'current': widget.state.activeWorkspaceTab == 'Jobs'
      },
      {
        'num': '4',
        'title': 'Placement',
        'done': step4,
        'current': widget.state.selectedJob != null
      },
      {'num': '5', 'title': 'Follow-up', 'done': step5, 'current': false},
    ];

    // Find current active step index
    int activeIndex = 0;
    for (int i = steps.length - 1; i >= 0; i--) {
      if (steps[i]['done'] as bool) {
        activeIndex = i;
        break;
      }
    }
    final activeStep = steps[activeIndex];
    final completedCount = steps.where((s) => s['done'] as bool).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header / Compact Bar (Always visible)
          InkWell(
            onTap: () {
              setState(() {
                _expanded = !_expanded;
              });
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        activeStep['num'] as String,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Stage ${activeStep['num']}: ${activeStep['title']}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$completedCount/5 completed',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: AppTheme.textMuted,
                  ),
                ],
              ),
            ),
          ),

          // Expanded Full 5-Phase Horizontal Stepper
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(
                  left: 12, right: 12, bottom: 10, top: 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(steps.length * 2 - 1, (i) {
                    if (i.isOdd) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Text('→',
                            style: TextStyle(color: Color(0xFFC0D1C8))),
                      );
                    }
                    final step = steps[i ~/ 2];
                    final isDone = step['done'] as bool;
                    final isCurrent = step['current'] as bool;

                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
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
                        const SizedBox(width: 5),
                        Text(
                          step['title'] as String,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isDone || isCurrent
                                ? FontWeight.w700
                                : FontWeight.w500,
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
            ),
        ],
      ),
    );
  }
}
