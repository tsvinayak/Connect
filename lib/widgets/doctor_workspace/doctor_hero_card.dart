import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class DoctorHeroCard extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const DoctorHeroCard({
    super.key,
    required this.doctor,
    required this.state,
  });

  Color _getStatusColor() {
    if (doctor.dnc) return AppTheme.tagRedText;
    final dueLower = doctor.due.toLowerCase();
    if (dueLower.contains('hot') ||
        doctor.intent.toLowerCase().contains('actively')) {
      return AppTheme.tagGreenText;
    }
    if (dueLower.contains('follow-up') || dueLower.contains('due')) {
      return const Color(0xFFD97706); // Amber
    }
    if (dueLower.contains('new') || doctor.owner == 'Unclaimed') {
      return AppTheme.statusNew;
    }
    return AppTheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    final associatedCount = state.associatedFor(doctor.id).length;
    final matchingJobsCount =
        state.jobs.where((j) => j.specialty == doctor.specialty).length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Badges
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Candidate / Doctor tag
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: doctor.candidate
                        ? AppTheme.tagGreenBg
                        : AppTheme.tagGrayBg,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    doctor.candidate ? 'CANDIDATE' : 'DOCTOR',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: doctor.candidate
                          ? AppTheme.tagGreenText
                          : AppTheme.tagGrayText,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),

                // Lead status badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        doctor.due,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Owner Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: doctor.owner == 'You'
                        ? const Color(0xFFE5F6F2)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    'Owner: ${doctor.owner}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: doctor.owner == 'You'
                          ? AppTheme.primary
                          : AppTheme.textMuted,
                    ),
                  ),
                ),

                // DNC Badge
                if (doctor.dnc)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.tagRedBg,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'DO NOT CALL',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.tagRedText,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Middle: Avatar + Name, Specialty, Preferences & Accessible Call Action
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFE8F0E9),
                  child: Text(
                    doctor.initials,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF456A54),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${doctor.specialty} · ${doctor.place}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.explore_outlined,
                              size: 12, color: AppTheme.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Pref: ${doctor.preference} · ${doctor.intent} (${doctor.experience})',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textMuted,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Direct accessible Call action in Hero
                ElevatedButton.icon(
                  onPressed: doctor.dnc ? null : state.startCall,
                  icon: const Icon(Icons.phone, size: 14),
                  label: const Text(
                    'Call',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE2E8F0),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    minimumSize: const Size(68, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Quick metadata footer strip (Applications, Vacancies, Next Action)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FBFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEBF1EE)),
              ),
              child: Row(
                children: [
                  _buildMiniInfo(
                    icon: Icons.assignment_outlined,
                    label: 'Applications',
                    value: '$associatedCount active',
                    onTap: () => state.setWorkspaceTab('Overview'),
                  ),
                  Container(
                    width: 1,
                    height: 20,
                    color: const Color(0xFFE2EBE6),
                  ),
                  _buildMiniInfo(
                    icon: Icons.work_outline,
                    label: 'Vacancies',
                    value: '$matchingJobsCount matches',
                    onTap: () => state.setWorkspaceTab('Jobs'),
                  ),
                  Container(
                    width: 1,
                    height: 20,
                    color: const Color(0xFFE2EBE6),
                  ),
                  _buildMiniInfo(
                    icon: Icons.event_outlined,
                    label: 'Next Action',
                    value: doctor.next,
                    onTap: () => state.setWorkspaceTab('Overview'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniInfo({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 12, color: AppTheme.primary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
