import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class RecruiterInsightsCard extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const RecruiterInsightsCard({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final insights = _generateInsights();
    if (insights.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F8F6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCDE4DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline,
                  size: 15, color: AppTheme.primary),
              const SizedBox(width: 6),
              const Text(
                'RECRUITER INSIGHTS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Text(
                '${insights.length} active',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...insights.map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 3),
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textPrimary,
                            height: 1.35,
                          ),
                          children: [
                            TextSpan(
                              text: '${insight.title}: ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(text: insight.detail),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  List<_InsightItem> _generateInsights() {
    final items = <_InsightItem>[];

    // 1. DNC Alert (Highest priority if present)
    if (doctor.dnc) {
      items.add(_InsightItem(
        title: 'Do Not Call Active',
        detail:
            'Doctor is marked DNC. Outbound calls and WhatsApp outreach are strictly restricted.',
      ));
    }

    // 2. Specialty & Vacancy Match
    final matchingSpecialtyJobs =
        state.jobs.where((j) => j.specialty == doctor.specialty).toList();
    if (matchingSpecialtyJobs.isNotEmpty) {
      items.add(_InsightItem(
        title: 'Specialty Fit',
        detail:
            '${matchingSpecialtyJobs.length} active ${doctor.specialty} vacancies available across Kerala.',
      ));
    }

    // 3. Location Preference Fit
    final preferredLocations = doctor.preference
        .split(',')
        .map((p) => p.trim().toLowerCase())
        .where((p) => p.isNotEmpty)
        .toList();
    if (preferredLocations.isNotEmpty) {
      final locationMatches = state.jobs.where((j) {
        final jobLoc = j.place.toLowerCase();
        final jobDist = (j.district ?? '').toLowerCase();
        return preferredLocations
            .any((loc) => jobLoc.contains(loc) || jobDist.contains(loc));
      }).length;
      if (locationMatches > 0 && items.length < 3) {
        items.add(_InsightItem(
          title: 'Location Match',
          detail:
              '$locationMatches openings match preferred districts (${doctor.preference}).',
        ));
      }
    }

    // 4. Follow-up / Open Tasks
    final openTasks =
        state.tasks.where((t) => t.doctorId == doctor.id && !t.done).toList();
    if (openTasks.isNotEmpty && items.length < 3) {
      final overdue =
          openTasks.any((t) => t.due.toLowerCase().contains('overdue'));
      items.add(_InsightItem(
        title: overdue ? 'Action Overdue' : 'Follow-up Due',
        detail:
            '${openTasks.length} pending task(s), latest: "${openTasks.first.text}".',
      ));
    } else if (doctor.next.isNotEmpty &&
        doctor.next != 'None' &&
        items.length < 3) {
      items.add(_InsightItem(
        title: 'Next Step',
        detail: '${doctor.next} (${doctor.due}).',
      ));
    }

    // Cap at 3 insights maximum
    return items.take(3).toList();
  }
}

class _InsightItem {
  final String title;
  final String detail;

  _InsightItem({required this.title, required this.detail});
}
