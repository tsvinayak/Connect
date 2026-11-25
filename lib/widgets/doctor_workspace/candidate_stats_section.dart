import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class CandidateStatsSection extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const CandidateStatsSection({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final applicationsCount = state.associatedFor(doctor.id).length;
    final matchingJobsCount =
        state.jobs.where((j) => j.specialty == doctor.specialty).length;
    final callsCount = state.calls.where((c) => c.doctorId == doctor.id).length;
    final openTasksCount =
        state.tasks.where((t) => t.doctorId == doctor.id && !t.done).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // If wide enough (e.g. tablet), show 4 in a row, otherwise 2x2 grid
          final isWide = constraints.maxWidth >= 500;
          final cardWidth = isWide
              ? ((constraints.maxWidth - 30) / 4).floorToDouble()
              : ((constraints.maxWidth - 12) / 2).floorToDouble();

          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildStatCard(
                width: cardWidth,
                title: 'Applications',
                count: applicationsCount,
                icon: Icons.assignment_outlined,
                iconColor: const Color(0xFF0F766E), // Teal
                bgColor: const Color(0xFFF0FDFA),
                onTap: () => state.setWorkspaceTab('Applications'),
              ),
              _buildStatCard(
                width: cardWidth,
                title: 'Active Jobs',
                count: matchingJobsCount,
                icon: Icons.work_outline,
                iconColor: const Color(0xFF2563EB), // Blue
                bgColor: const Color(0xFFEFF6FF),
                onTap: () => state.setWorkspaceTab('Jobs'),
              ),
              _buildStatCard(
                width: cardWidth,
                title: 'Calls Logged',
                count: callsCount,
                icon: Icons.phone_callback_outlined,
                iconColor: const Color(0xFF7C3AED), // Purple
                bgColor: const Color(0xFFF5F3FF),
                onTap: () => state.setWorkspaceTab('History'),
              ),
              _buildStatCard(
                width: cardWidth,
                title: 'Open Tasks',
                count: openTasksCount,
                icon: Icons.check_circle_outline,
                iconColor: openTasksCount > 0
                    ? const Color(0xFFD97706) // Amber if pending
                    : const Color(0xFF059669), // Green
                bgColor: openTasksCount > 0
                    ? const Color(0xFFFFFBEB)
                    : const Color(0xFFECFDF5),
                onTap: () => state.setWorkspaceTab('Overview'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required double width,
    required String title,
    required int count,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
