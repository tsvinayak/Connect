import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../models/job.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class OpportunityCard extends StatelessWidget {
  final Job job;
  final Doctor doctor;
  final AppState state;

  const OpportunityCard({
    super.key,
    required this.job,
    required this.doctor,
    required this.state,
  });

  Color _getMatchColor(int score) {
    if (score >= 90) return AppTheme.tagGreenText;
    if (score >= 75) return const Color(0xFFD97706);
    return AppTheme.textMuted;
  }

  List<String> _getMatchReasons() {
    final reasons = <String>[];

    // 1. Specialty Match
    if (job.specialty == doctor.specialty) {
      reasons.add('Matches candidate specialty (${doctor.specialty})');
    }

    // 2. Preferred Location Match
    final doctorLocs = doctor.preference
        .toLowerCase()
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final jobPlace = job.place.toLowerCase();
    final jobDist = (job.district ?? '').toLowerCase();
    if (doctorLocs
        .any((loc) => jobPlace.contains(loc) || jobDist.contains(loc))) {
      reasons.add('In preferred district (${job.place})');
    }

    // 3. Application Pipeline Status
    final existingAssoc =
        state.associatedFor(doctor.id).cast<dynamic>().firstWhere(
              (a) => a.jobId == job.id,
              orElse: () => null,
            );
    if (existingAssoc != null) {
      reasons.add('Current pipeline stage: ${existingAssoc.stage}');
    }

    // 4. Elite Facility
    if (job.elite) {
      reasons.add('✦ Elite verified healthcare vacancy');
    }

    return reasons;
  }

  @override
  Widget build(BuildContext context) {
    final isMatchingSpecialty = job.specialty == doctor.specialty;
    final matchScore = isMatchingSpecialty ? job.score : null;
    final matchColor =
        matchScore != null ? _getMatchColor(matchScore) : AppTheme.textMuted;
    final reasons = _getMatchReasons();

    final existingAssoc =
        state.associatedFor(doctor.id).cast<dynamic>().firstWhere(
              (a) => a.jobId == job.id,
              orElse: () => null,
            );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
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
          // Top row: Elite / Open badge + Match Score
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: job.elite ? AppTheme.tagGoldBg : AppTheme.tagGrayBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  job.elite ? '✦ ELITE VACANCY' : 'OPEN VACANCY',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color:
                        job.elite ? AppTheme.tagGoldText : AppTheme.tagGrayText,
                  ),
                ),
              ),
              if (matchScore != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: matchColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 12, color: matchColor),
                      const SizedBox(width: 4),
                      Text(
                        '$matchScore% match',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: matchColor,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const Text(
                  'Explore role',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Job Title & Hospital
          Text(
            job.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(Icons.apartment_outlined,
                  size: 13, color: AppTheme.textMuted),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  job.hospital,
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              const Text('·', style: TextStyle(color: AppTheme.textMuted)),
              const SizedBox(width: 6),
              const Icon(Icons.location_on_outlined,
                  size: 13, color: AppTheme.textMuted),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  '${job.place} · Full-time',
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Salary
          Text(
            job.salary,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.primary,
            ),
          ),

          // Match Reasons (Data-grounded)
          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAF8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5EDE8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MATCH REASONS',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...reasons.map((reason) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.check_circle,
                                  size: 12, color: AppTheme.primary),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                reason,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],

          // Associated status if already applied
          if (existingAssoc != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      size: 14, color: AppTheme.tagGreenText),
                  const SizedBox(width: 6),
                  Text(
                    'Application in pipeline: ${existingAssoc.stage}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.tagGreenText,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),
          // View Job / Associated Job Workspace Button
          ElevatedButton(
            onPressed: () {
              if (existingAssoc != null) {
                state.selectAssociatedJob(existingAssoc);
              } else {
                state.selectJob(job);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  existingAssoc != null ? AppTheme.primary : Colors.white,
              foregroundColor:
                  existingAssoc != null ? Colors.white : AppTheme.textPrimary,
              elevation: 0,
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              side: BorderSide(
                color:
                    existingAssoc != null ? AppTheme.primary : AppTheme.border,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  existingAssoc != null
                      ? 'Open Associated Job (${existingAssoc.stage})'
                      : 'View vacancy details',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: existingAssoc != null
                        ? Colors.white
                        : AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_outward,
                  size: 14,
                  color: existingAssoc != null
                      ? Colors.white
                      : AppTheme.textPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
