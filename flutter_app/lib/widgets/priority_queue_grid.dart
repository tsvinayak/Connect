import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class PriorityQueueGrid extends StatelessWidget {
  final AppState state;

  const PriorityQueueGrid({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.bolt, size: 18, color: AppTheme.statusFollowUp),
            const SizedBox(width: 6),
            const Text(
              'Recruiter Priority Queue',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const Spacer(),
            Text(
              'Sorted by Action Urgency',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted.withValues(alpha: 0.9)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildQueueCard(
                title: 'Follow-Ups Due',
                badgeText: 'URGENT',
                count: state.followUpsDueCount,
                actionLabel: 'Work Queue →',
                accentColor: AppTheme.statusFollowUp,
                accentBg: AppTheme.statusFollowUpBg,
                icon: Icons.notifications_active_outlined,
                isActive: state.filterOwnership == 'Follow-up due',
                onTap: () => state.setOwnershipFilter(
                  state.filterOwnership == 'Follow-up due'
                      ? 'All doctors'
                      : 'Follow-up due',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildQueueCard(
                title: 'New Candidates',
                badgeText: 'UNTOUCHED',
                count: state.newCandidatesCount,
                actionLabel: 'First Call →',
                accentColor: AppTheme.statusNew,
                accentBg: AppTheme.statusNewBg,
                icon: Icons.person_add_alt_1_outlined,
                isActive: state.filterOwnership == 'Never called',
                onTap: () => state.setOwnershipFilter(
                  state.filterOwnership == 'Never called'
                      ? 'All doctors'
                      : 'Never called',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildQueueCard(
                title: 'Hot Leads',
                badgeText: 'HIGH INTENT',
                count: state.hotLeadsCount,
                actionLabel: 'Fast Pitch →',
                accentColor: AppTheme.statusHotLead,
                accentBg: AppTheme.statusHotLeadBg,
                icon: Icons.whatshot_outlined,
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
              child: _buildQueueCard(
                title: 'Unclaimed Pool',
                badgeText: 'OPEN',
                count: state.unclaimedCount,
                actionLabel: 'Claim Doctor →',
                accentColor: AppTheme.statusUnclaimed,
                accentBg: AppTheme.statusUnclaimedBg,
                icon: Icons.group_add_outlined,
                isActive: state.filterOwnership == 'Unclaimed',
                onTap: () => state.setOwnershipFilter(
                  state.filterOwnership == 'Unclaimed'
                      ? 'All doctors'
                      : 'Unclaimed',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQueueCard({
    required String title,
    required String badgeText,
    required int count,
    required String actionLabel,
    required Color accentColor,
    required Color accentBg,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isActive ? accentBg : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? accentColor : AppTheme.border,
              width: isActive ? 1.6 : 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 8,
                offset: Offset(0, 2),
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
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: accentColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                actionLabel,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
