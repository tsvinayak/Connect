import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../state/app_state.dart';

class EnhancedDoctorCard extends StatelessWidget {
  final Doctor doctor;
  final int index;
  final AppState state;

  const EnhancedDoctorCard({
    super.key,
    required this.doctor,
    required this.index,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final matchScore = state.topMatchScoreFor(doctor);
    final associatedCount = state.associatedFor(doctor.id).length;
    final recentCalls =
        state.calls.where((c) => c.doctorId == doctor.id).toList();
    final recentNotes =
        state.notes.where((n) => n.doctorId == doctor.id).toList();

    // Determine lead status & strip color
    final statusConfig = _determineStatus(doctor);

    final avatarBg =
        AppTheme.avatarColors[index % AppTheme.avatarColors.length];
    final avatarColor =
        AppTheme.avatarTextColors[index % AppTheme.avatarTextColors.length];

    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A174D3F),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 4px Semantic Status Strip
              Container(
                width: 4.5,
                color: statusConfig.color,
              ),

              // Card Content Body
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row: Avatar + Name/Specialty + Badges
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: avatarBg,
                            child: Text(
                              doctor.initials,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: avatarColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        doctor.name,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (doctor.plus) ...[
                                      const SizedBox(width: 5),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.tagGoldBg,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          '★ PLUS',
                                          style: TextStyle(
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.tagGoldText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  doctor.specialty,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Lead Status Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusConfig.bg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: statusConfig.color
                                          .withValues(alpha: 0.2)),
                                ),
                                child: Text(
                                  statusConfig.label,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: statusConfig.color,
                                  ),
                                ),
                              ),

                              // Real AI Match Score (only if a real match score is available)
                              if (matchScore != null) ...[
                                const SizedBox(height: 4),
                                _buildMatchScoreBadge(matchScore),
                              ],
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Meta Chips Row: Location, Experience, Active Jobs
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _buildMetaItem(Icons.location_on_outlined,
                              doctor.place.split(',')[0]),
                          _buildMetaItem(
                              Icons.access_time_outlined, doctor.experience),
                          _buildMetaItem(
                            Icons.work_outline,
                            '$associatedCount ${associatedCount == 1 ? 'Job' : 'Jobs'} Linked',
                          ),
                          if (doctor.owner == 'Unclaimed')
                            _buildMetaItem(
                                Icons.lock_open_outlined, 'Unclaimed Pool',
                                isHighlight: true),
                        ],
                      ),

                      // Next Follow-Up / Last Activity Summary
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppTheme.border.withValues(alpha: 0.6)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              doctor.dnc
                                  ? Icons.block
                                  : Icons.calendar_today_outlined,
                              size: 13,
                              color: doctor.dnc
                                  ? AppTheme.statusDnc
                                  : AppTheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                doctor.dnc
                                    ? 'DNC Active · Candidate requested no outbound contact'
                                    : 'Next: ${doctor.next} (${doctor.due})',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: doctor.dnc
                                      ? AppTheme.statusDnc
                                      : AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (recentCalls.isNotEmpty) ...[
                              const SizedBox(width: 4),
                              Text(
                                '• Last: ${recentCalls.first.outcome}',
                                style: const TextStyle(
                                    fontSize: 10, color: AppTheme.textMuted),
                              ),
                            ] else if (recentNotes.isNotEmpty) ...[
                              const SizedBox(width: 4),
                              Text(
                                '• ${recentNotes.first.date}',
                                style: const TextStyle(
                                    fontSize: 10, color: AppTheme.textMuted),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),
                      const Divider(height: 1, color: AppTheme.divider),
                      const SizedBox(height: 8),

                      // Recruiter Action Toolbar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // 1. Call Action
                          _buildActionButton(
                            context: context,
                            icon: Icons.phone,
                            label: 'Call',
                            isDisabled: doctor.dnc,
                            disabledReason: 'DNC Restricted',
                            color: AppTheme.primary,
                            onTap: () {
                              state.selectDoctor(doctor);
                              state.startCall();
                            },
                          ),

                          // 2. WhatsApp Action
                          _buildActionButton(
                            context: context,
                            icon: Icons.chat_bubble_outline,
                            label: 'WhatsApp',
                            isDisabled: doctor.dnc,
                            disabledReason: 'DNC Restricted',
                            color: const Color(0xFF25D366),
                            onTap: () => _openWhatsAppSheet(context, doctor),
                          ),

                          // 3. Schedule Follow-Up Action
                          _buildActionButton(
                            context: context,
                            icon: Icons.event_available_outlined,
                            label: 'Follow-Up',
                            isDisabled: doctor.dnc,
                            disabledReason: 'DNC Restricted',
                            color: AppTheme.statusFollowUp,
                            onTap: () =>
                                _openScheduleFollowUpDialog(context, doctor),
                          ),

                          // 4. Open Profile Action
                          _buildActionButton(
                            context: context,
                            icon: Icons.person_outline,
                            label: 'Profile',
                            isDisabled: false,
                            color: AppTheme.textPrimary,
                            onTap: () => state.selectDoctor(doctor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaItem(IconData icon, String text,
      {bool isHighlight = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: 13,
            color: isHighlight ? AppTheme.statusUnclaimed : AppTheme.textMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
            color: isHighlight ? AppTheme.statusUnclaimed : AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildMatchScoreBadge(int score) {
    Color textColor;
    Color bgColor;

    if (score >= 90) {
      textColor = AppTheme.matchHighText;
      bgColor = AppTheme.matchHighBg;
    } else if (score >= 75) {
      textColor = AppTheme.matchMedText;
      bgColor = AppTheme.matchMedBg;
    } else {
      textColor = AppTheme.matchLowText;
      bgColor = AppTheme.matchLowBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: textColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 10, color: textColor),
          const SizedBox(width: 3),
          Text(
            '$score% Match',
            style: TextStyle(
                fontSize: 9.5, fontWeight: FontWeight.w800, color: textColor),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isDisabled,
    String? disabledReason,
    required Color color,
    required VoidCallback onTap,
  }) {
    if (isDisabled) {
      return Tooltip(
        message: disabledReason ?? 'Action unavailable',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.surfaceMuted,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 14, color: AppTheme.textMuted.withValues(alpha: 0.4)),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }

  _StatusConfig _determineStatus(Doctor d) {
    if (d.dnc) {
      return const _StatusConfig(
          'Do Not Call', AppTheme.statusDnc, AppTheme.statusDncBg);
    }
    if (['Due today', 'Overdue'].contains(d.due)) {
      return const _StatusConfig(
          'Follow-Up Due', AppTheme.statusFollowUp, AppTheme.statusFollowUpBg);
    }
    if (d.intent == 'Actively looking') {
      return const _StatusConfig(
          'Hot Lead', AppTheme.statusHotLead, AppTheme.statusHotLeadBg);
    }
    if (d.due == 'Never called') {
      return const _StatusConfig(
          'New Candidate', AppTheme.statusNew, AppTheme.statusNewBg);
    }
    return const _StatusConfig(
        'Warm Lead', AppTheme.statusWarm, AppTheme.statusWarmBg);
  }

  void _openWhatsAppSheet(BuildContext context, Doctor doc) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.chat, color: Color(0xFF25D366)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WhatsApp Outreach · ${doc.name}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Specialty: ${doc.specialty} · ${doc.place}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: Text(
                'Hi ${doc.name}, this is Ansal from Lakeside Recruitment. We noticed your experience in ${doc.specialty} and wanted to share newly opened consultant positions in ${doc.place.split(',')[0]}. Would you be open for a quick conversation?',
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textPrimary, height: 1.4),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'WhatsApp template prepared for ${doc.name} · Direct API ready'),
                      backgroundColor: AppTheme.primary,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.send, size: 16),
                label: const Text('Send WhatsApp Outreach',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openScheduleFollowUpDialog(BuildContext context, Doctor doc) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );

    if (pickedDate != null && context.mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 10, minute: 30),
      );

      final followUpDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? 10,
        pickedTime?.minute ?? 30,
      );

      state.createTask(
        doc.id,
        'Scheduled follow-up with ${doc.name}',
        followUpDateTime,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Follow-up scheduled with ${doc.name} for ${pickedDate.day}/${pickedDate.month}'),
            backgroundColor: AppTheme.primary,
          ),
        );
      }
    }
  }
}

class _StatusConfig {
  final String label;
  final Color color;
  final Color bg;

  const _StatusConfig(this.label, this.color, this.bg);
}
