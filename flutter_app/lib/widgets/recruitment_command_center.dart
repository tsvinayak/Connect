import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class RecruitmentCommandCenter extends StatelessWidget {
  final AppState state;

  const RecruitmentCommandCenter({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.dashboard_customize_outlined,
                size: 18, color: AppTheme.primary),
            const SizedBox(width: 8),
            const Text(
              'Recruitment Command Center',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Text(
                '${state.doctors.length} Doctors Live',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 2x2 Grid
        Row(
          children: [
            Expanded(
              child: _buildKpiCard(
                title: 'Calls Due Today',
                count: state.callsDueTodayCount,
                subtitle: 'Ready for outbound',
                icon: Icons.phone_forwarded,
                accentColor: AppTheme.statusFollowUp,
                accentBg: AppTheme.statusFollowUpBg,
                isActive: state.filterOwnership == 'Calls due today',
                onTap: () => state.setOwnershipFilter(
                  state.filterOwnership == 'Calls due today'
                      ? 'All doctors'
                      : 'Calls due today',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildKpiCard(
                title: 'Follow-Ups Due',
                count: state.followUpsDueCount,
                subtitle: 'Pending action items',
                icon: Icons.alarm,
                accentColor: AppTheme.statusFollowUp,
                accentBg: AppTheme.statusFollowUpBg,
                isActive: state.filterOwnership == 'Follow-up due',
                onTap: () => state.setOwnershipFilter(
                  state.filterOwnership == 'Follow-up due'
                      ? 'All doctors'
                      : 'Follow-up due',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildKpiCard(
                title: 'Hot Leads',
                count: state.hotLeadsCount,
                subtitle: 'Actively searching',
                icon: Icons.local_fire_department,
                accentColor: AppTheme.statusHotLead,
                accentBg: AppTheme.statusHotLeadBg,
                isActive: state.filterOwnership == 'Hot leads',
                onTap: () => state.setOwnershipFilter(
                  state.filterOwnership == 'Hot leads'
                      ? 'All doctors'
                      : 'Hot leads',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildKpiCard(
                title: 'Active Applications',
                count: state.activeApplicationsCount,
                subtitle: 'Candidates in review',
                icon: Icons.assignment_turned_in_outlined,
                accentColor: AppTheme.primary,
                accentBg: const Color(0xFFEAF4EF),
                isActive: state.filterOwnership == 'Active applications',
                onTap: () => state.setOwnershipFilter(
                  state.filterOwnership == 'Active applications'
                      ? 'All doctors'
                      : 'Active applications',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required int count,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required Color accentBg,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? accentBg.withValues(alpha: 0.9) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? accentColor : AppTheme.border,
              width: isActive ? 1.8 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isActive
                    ? accentColor.withValues(alpha: 0.12)
                    : const Color(0x081A4D3E),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: accentBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 16, color: accentColor),
                  ),
                  if (isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'FILTERED',
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isActive ? accentColor : AppTheme.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
