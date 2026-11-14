import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class CompactKpiBar extends StatelessWidget {
  final AppState state;

  const CompactKpiBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Card 1: Follow-Ups
        Expanded(
          child: _buildCard(
            title: 'Follow-Ups',
            count: state.followUpsDueCount,
            icon: Icons.alarm_outlined,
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
        const SizedBox(width: 8),

        // Card 2: Hot Leads
        Expanded(
          child: _buildCard(
            title: 'Hot Leads',
            count: state.hotLeadsCount,
            icon: Icons.whatshot_outlined,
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
        const SizedBox(width: 8),

        // Card 3: All Doctors
        Expanded(
          child: _buildCard(
            title: 'All Doctors',
            count: state.doctors.length,
            icon: Icons.people_outline,
            accentColor: AppTheme.primary,
            accentBg: const Color(0xFFEAF4EF),
            isActive: state.filterOwnership == 'All doctors' &&
                !state.hasActiveFilters,
            onTap: state.clearAllFilters,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required int count,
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
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? accentBg : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? accentColor : AppTheme.border,
              width: isActive ? 1.6 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isActive
                    ? accentColor.withValues(alpha: 0.1)
                    : const Color(0x06000000),
                blurRadius: 8,
                offset: const Offset(0, 2),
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
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: accentBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 15, color: accentColor),
                  ),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: accentColor,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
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
