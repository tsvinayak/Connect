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
    final statusConfig = _determineStatus(doctor);
    final avatarBg =
        AppTheme.avatarColors[index % AppTheme.avatarColors.length];
    final avatarColor =
        AppTheme.avatarTextColors[index % AppTheme.avatarTextColors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => state.selectDoctor(doctor),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Row: Avatar + Name + Specialty + Badges
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: avatarBg,
                      child: Text(
                        doctor.initials,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: avatarColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Doctor Name + Tags (PLUS / Candidate)
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  doctor.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                    letterSpacing: -0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (doctor.plus) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: AppTheme.tagGoldBg,
                                    borderRadius: BorderRadius.circular(4),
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
                              if (doctor.candidate) ...[
                                const SizedBox(width: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2FE),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Candidate',
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0284C7),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),

                          // Specialty & Experience
                          Row(
                            children: [
                              Text(
                                doctor.specialty,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              if (doctor.experience.isNotEmpty) ...[
                                Text(
                                  ' · ${doctor.experience}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Badges Column: Status Badge + Match Score
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: statusConfig.bg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color:
                                    statusConfig.color.withValues(alpha: 0.2)),
                          ),
                          child: Text(
                            statusConfig.label,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: statusConfig.color,
                            ),
                          ),
                        ),
                        if (matchScore != null && matchScore >= 75) ...[
                          const SizedBox(height: 4),
                          _buildMatchScoreBadge(matchScore),
                        ],
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // 2. Metadata Row: Preferred Location & Ownership Status
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      // Preferred location
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 13, color: Color(0xFF64748B)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Prefers: ${doctor.preference}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF475569),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Ownership status
                      _buildOwnershipBadge(doctor.owner),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 3. Next Step Callout
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_forward_rounded,
                          size: 13, color: Color(0xFF2563EB)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Next: ${doctor.next}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (doctor.due.isNotEmpty &&
                          doctor.due != 'Never called') ...[
                        const SizedBox(width: 6),
                        _buildDueBadge(doctor.due),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 10),

                // 4. Action Buttons: Call, WhatsApp, Follow-Up
                Row(
                  children: [
                    // 1. Call Action
                    Expanded(
                      child: _buildActionButton(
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
                    ),
                    const SizedBox(width: 8),

                    // 2. WhatsApp Action
                    Expanded(
                      child: _buildActionButton(
                        context: context,
                        icon: Icons.chat_bubble_outline,
                        label: 'WhatsApp',
                        isDisabled: doctor.dnc,
                        disabledReason: 'DNC Restricted',
                        color: const Color(0xFF25D366),
                        onTap: () => _openWhatsAppSheet(context, doctor),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // 3. Follow-Up Action
                    Expanded(
                      child: _buildActionButton(
                        context: context,
                        icon: Icons.calendar_today_outlined,
                        label: 'Follow-Up',
                        isDisabled: doctor.dnc,
                        disabledReason: 'DNC Restricted',
                        color: AppTheme.statusFollowUp,
                        onTap: () =>
                            _openScheduleFollowUpDialog(context, doctor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOwnershipBadge(String owner) {
    final isMine = owner.toLowerCase() == 'you';
    final isUnclaimed = owner.toLowerCase() == 'unclaimed';

    Color bg;
    Color text;
    String label;
    IconData icon;

    if (isMine) {
      bg = const Color(0xFFDFF5EE);
      text = const Color(0xFF0F766E);
      label = 'Assigned to You';
      icon = Icons.person;
    } else if (isUnclaimed) {
      bg = const Color(0xFFF3E8FF);
      text = const Color(0xFF7E22CE);
      label = 'Unclaimed Pool';
      icon = Icons.radio_button_unchecked;
    } else {
      bg = const Color(0xFFE2E8F0);
      text = const Color(0xFF334155);
      label = owner;
      icon = Icons.person_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: text),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDueBadge(String due) {
    Color bg;
    Color text;

    if (due == 'Due today') {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFFD97706);
    } else if (due == 'Overdue') {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFDC2626);
    } else if (due == 'Tomorrow') {
      bg = const Color(0xFFE0F2FE);
      text = const Color(0xFF0284C7);
    } else if (due == 'Do not call') {
      bg = const Color(0xFFF1F5F9);
      text = const Color(0xFF64748B);
    } else {
      bg = const Color(0xFFF1F5F9);
      text = const Color(0xFF475569);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        due,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }

  Widget _buildMatchScoreBadge(int score) {
    Color textColor;
    Color bgColor;

    if (score >= 90) {
      textColor = AppTheme.matchHighText;
      bgColor = AppTheme.matchHighBg;
    } else {
      textColor = AppTheme.matchMedText;
      bgColor = AppTheme.matchMedBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: textColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 9, color: textColor),
          const SizedBox(width: 3),
          Text(
            '$score% Match',
            style: TextStyle(
                fontSize: 9, fontWeight: FontWeight.w800, color: textColor),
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
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 13, color: AppTheme.textMuted.withValues(alpha: 0.35)),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted.withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: color),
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
          'New', AppTheme.statusNew, AppTheme.statusNewBg);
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
            const SizedBox(height: 14),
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
