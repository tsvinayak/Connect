import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class WorkspaceTabs extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const WorkspaceTabs({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final matchingJobsCount =
        state.jobs.where((j) => j.specialty == doctor.specialty).length;
    final applicationsCount = state.associatedFor(doctor.id).length;
    final activityCount =
        state.calls.where((c) => c.doctorId == doctor.id).length +
            state.notes.where((n) => n.doctorId == doctor.id).length;

    // Mobile 4-tab layout: Doctor Overview, Jobs, Applications, Activity
    final tabs = [
      _TabDef(label: 'Doctor Overview', stateKey: 'Overview', count: null),
      _TabDef(
          label: 'Jobs',
          stateKey: 'Jobs',
          count: matchingJobsCount > 0 ? matchingJobsCount : null),
      _TabDef(
          label: 'Applications',
          stateKey: 'Applications',
          count: applicationsCount > 0 ? applicationsCount : null),
      _TabDef(
          label: 'Activity',
          stateKey: 'History',
          count: activityCount > 0 ? activityCount : null),
    ];

    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2EBE6), width: 1.5),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.map((tab) {
            final isActive = state.activeWorkspaceTab == tab.stateKey;

            return InkWell(
              onTap: () => state.setWorkspaceTab(tab.stateKey),
              splashColor: AppTheme.primary.withValues(alpha: 0.08),
              highlightColor: Colors.transparent,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isActive ? AppTheme.primary : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tab.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isActive ? FontWeight.w800 : FontWeight.w600,
                        color: isActive ? AppTheme.primary : AppTheme.textMuted,
                      ),
                    ),
                    if (tab.count != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppTheme.primary
                              : const Color(0xFFE2EBE6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${tab.count}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isActive ? Colors.white : AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _TabDef {
  final String label;
  final String stateKey;
  final int? count;

  _TabDef({
    required this.label,
    required this.stateKey,
    this.count,
  });
}
