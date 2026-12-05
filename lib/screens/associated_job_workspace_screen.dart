import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../models/job.dart';
import '../models/associated_job.dart';
import '../models/task_item.dart';
import '../state/app_state.dart';
import '../widgets/breadcrumbs_bar.dart';

class AssociatedJobWorkspaceScreen extends StatefulWidget {
  final Doctor doctor;
  final Job job;
  final AppState state;

  const AssociatedJobWorkspaceScreen({
    super.key,
    required this.doctor,
    required this.job,
    required this.state,
  });

  @override
  State<AssociatedJobWorkspaceScreen> createState() =>
      _AssociatedJobWorkspaceScreenState();
}

class _AssociatedJobWorkspaceScreenState
    extends State<AssociatedJobWorkspaceScreen> {
  bool _consentChecked = false;
  bool _isStageTransitioning = false;
  final TextEditingController _commentCtrl = TextEditingController();

  static const List<String> _stages = [
    'Interested',
    'Applied',
    'Shortlisted',
    'Interview scheduled',
    'Offer made',
    'Joined',
    'Dropped',
  ];

  static const List<String> _dropReasons = [
    'Candidate declined salary / compensation package',
    'Candidate accepted an alternative offer',
    'Hospital selected another candidate',
    'Location or commute distance not feasible',
    'Duty schedule / on-call arrangement conflict',
    'Candidate withdrew interest after initial review',
    'Other reason',
  ];

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  AssociatedJob? _getAssociated() {
    return widget.state
        .associatedFor(widget.doctor.id)
        .cast<AssociatedJob?>()
        .firstWhere(
          (a) => a?.jobId == widget.job.id,
          orElse: () => null,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final doctor = widget.doctor;
    final job = widget.job;
    final associated = _getAssociated();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumbs
          BreadcrumbsBar(
            doctor: doctor,
            job: job,
            isInCall: false,
            onHome: () => state.selectDoctor(null),
            onDoctor: () => state.selectJob(null),
          ),
          const SizedBox(height: 10),

          // 1. Header (Doctor details, Job title, Hospital, Current stage)
          _buildHeader(doctor, job, associated),
          const SizedBox(height: 16),

          // 2. Overview (Application/request details, Relevant job information)
          _buildOverviewSection(doctor, job, associated),
          const SizedBox(height: 16),

          // 3. Stage Tracking (Interested, Applied, Shortlisted, Interview scheduled, Offer made, Joined, Dropped)
          if (associated != null) ...[
            _buildStageTrackingSection(doctor, job, associated),
            const SizedBox(height: 16),

            // 4. Tasks (Assigned person, Due date/time, Completion status, Doctor call or HR call)
            _buildTasksSection(doctor, job),
            const SizedBox(height: 16),

            // 5. Internal Comments
            _buildInternalCommentsSection(associated),
            const SizedBox(height: 16),

            // 6. Shared Chronological Timeline (Doctor desk activity, Hospital desk activity)
            _buildSharedTimelineSection(doctor, job, associated),
            const SizedBox(height: 16),

            // 7. Callback Request, where supported
            _buildCallbackSection(doctor, job),
          ],

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION 1: HEADER
  // ==========================================
  Widget _buildHeader(Doctor doctor, Job job, AssociatedJob? associated) {
    final stageText = associated?.stage ?? 'Not Associated';
    final officialText = associated?.official ?? 'No Application';

    return Container(
      padding: const EdgeInsets.all(18),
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
          // Doctor Details Row
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFE8F4F0),
                child: Text(
                  doctor.initials,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (doctor.verified) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.check_circle,
                              size: 16, color: Color(0xFF10B981)),
                        ],
                        if (doctor.plus) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.tagGoldBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'PLUS',
                              style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.tagGoldText),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${doctor.specialty} · ${doctor.experience} exp · ${doctor.place}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: doctor.dnc
                    ? null
                    : () => widget.state.startCall(jobContext: job),
                icon: const Icon(Icons.phone, size: 14),
                label: const Text('Call',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE2E8F0),
                  disabledForegroundColor: const Color(0xFF94A3B8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: const Size(64, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),

          if (doctor.dnc) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 16, color: Color(0xFFDC2626)),
                  SizedBox(width: 6),
                  Text(
                    'Do Not Call: doctor has opted out of recruitment outreach.',
                    style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFFDC2626),
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],

          const Divider(height: 24, thickness: 1, color: AppTheme.border),

          // Job Title & Hospital
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (job.elite) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.tagGoldBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              '✦ ELITE VACANCY',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.tagGoldText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          job.id.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${job.hospital} · ${job.place} (${job.effectiveDistrict} District)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: job.open ? AppTheme.tagGreenBg : AppTheme.tagGrayBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  job.open ? 'Open' : 'Closed',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color:
                        job.open ? AppTheme.tagGreenText : AppTheme.tagGrayText,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Stage & Shared Desk Status Bar
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2EBE6)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.hub_outlined,
                        size: 15, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    const Text(
                      'Shared Stage: ',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color:
                            _getStageColor(stageText).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        stageText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: _getStageColor(stageText),
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E7FF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Official: $officialText',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3730A3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION 2: OVERVIEW
  // ==========================================
  Widget _buildOverviewSection(
      Doctor doctor, Job job, AssociatedJob? associated) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Opportunity & Application Overview',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.tagGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${job.score}% Match',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Relevant Job Information
          Text(
            job.description,
            style: const TextStyle(
                fontSize: 13, color: AppTheme.textMuted, height: 1.4),
          ),
          const SizedBox(height: 12),

          // Key metrics row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _buildInfoRow('Compensation', job.salary,
                    isHighlight: true, highlightColor: AppTheme.primary),
                _buildInfoRow('Specialty Requirement', job.specialty),
                _buildInfoRow('Hospital HR Lead', job.hr),
                _buildInfoRow(
                    'Desk Collaboration',
                    associated != null
                        ? 'Doctor Desk (Candidate) ⇄ Hospital Desk'
                        : 'Doctor Desk ⇄ Hospital Desk'),
                if (associated != null) ...[
                  _buildInfoRow('Associated ID', associated.id.toUpperCase()),
                  _buildInfoRow('Current Stage', associated.stage),
                  _buildInfoRow('Official Placement Status',
                      associated.official ?? 'Pending submission'),
                  if (associated.dropReason != null)
                    _buildInfoRow('Drop Reason', associated.dropReason!,
                        isHighlight: true,
                        highlightColor: const Color(0xFFDC2626)),
                ],
              ],
            ),
          ),

          // Application Actions if NOT yet associated
          if (associated == null) ...[
            const SizedBox(height: 16),
            const Text(
              'Associate Doctor to Vacancy',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Doctor consent is mandatory before submitting or requesting placement details.',
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _consentChecked,
              onChanged: doctor.dnc
                  ? null
                  : (v) => setState(() => _consentChecked = v ?? false),
              title: const Text(
                'The doctor explicitly agreed to this vacancy.',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: (!doctor.dnc && job.open && _consentChecked)
                        ? () {
                            final ok = widget.state
                                .simulateApply(doctor, job, _consentChecked);
                            if (ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Candidate application submitted. Associated Job created.'),
                                ),
                              );
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: const Text('Simulate Apply on Behalf'),
                  ),
                ),
                if (job.elite) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: (!doctor.dnc && job.open && _consentChecked)
                          ? () {
                              final ok = widget.state.simulateRequestDetails(
                                  doctor, job, _consentChecked);
                              if (ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Elite details requested. Candidate marked Interested.'),
                                  ),
                                );
                              }
                            }
                          : null,
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        minimumSize: const Size.fromHeight(44),
                      ),
                      child: const Text('Request Details'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // SECTION 3: STAGE TRACKING
  // ==========================================
  Widget _buildStageTrackingSection(
      Doctor doctor, Job job, AssociatedJob associated) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final currentAssociated = _getAssociated() ?? associated;
        final currentDoctor = widget.state.doctors.cast<Doctor?>().firstWhere(
                  (d) => d?.id == doctor.id,
                  orElse: () => doctor,
                ) ??
            doctor;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Stage Tracking & Progression',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _getStageColor(currentAssociated.stage)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      currentAssociated.stage,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _getStageColor(currentAssociated.stage),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Stage updates sync across Doctor Desk and Hospital Desk. Shortlisted, Joined and Dropped update official application status; Interview and Offer are tracking-only.',
                style: TextStyle(
                    fontSize: 12, color: AppTheme.textMuted, height: 1.4),
              ),
              const SizedBox(height: 14),

              // Visual 7-Stage Horizontal Pipeline Track
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _stages.map((stage) {
                    final isCurrent = currentAssociated.stage == stage;
                    final isPast = _stages.indexOf(currentAssociated.stage) >
                            _stages.indexOf(stage) &&
                        currentAssociated.stage != 'Dropped';
                    final isDropped = stage == 'Dropped';

                    return Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? _getStageColor(stage)
                            : isPast
                                ? const Color(0xFFE8F4F0)
                                : isDropped
                                    ? const Color(0xFFFEF2F2)
                                    : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isCurrent
                              ? _getStageColor(stage)
                              : isPast
                                  ? const Color(0xFFB2DCD0)
                                  : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isPast)
                            const Icon(Icons.check,
                                size: 13, color: AppTheme.primary)
                          else if (isCurrent)
                            const Icon(Icons.arrow_right,
                                size: 15, color: Colors.white)
                          else if (isDropped)
                            const Icon(Icons.close,
                                size: 12, color: Color(0xFFDC2626)),
                          const SizedBox(width: 4),
                          Text(
                            stage,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isCurrent
                                  ? FontWeight.w800
                                  : isPast
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                              color: isCurrent
                                  ? Colors.white
                                  : isPast
                                      ? AppTheme.primary
                                      : isDropped
                                          ? const Color(0xFFDC2626)
                                          : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),
              const Divider(height: 1, color: AppTheme.border),
              const SizedBox(height: 14),

              // Stage Action Chips
              const Text(
                'Transition Stage (Permitted Actions):',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _stages.map((stage) {
                  final isCurrent = currentAssociated.stage == stage;
                  final stageColor = _getStageColor(stage);
                  return ActionChip(
                    avatar: Icon(
                      _getStageIcon(stage),
                      size: 15,
                      color: isCurrent ? Colors.white : stageColor,
                    ),
                    label: Text(stage),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                      color: isCurrent ? Colors.white : AppTheme.textPrimary,
                    ),
                    color: WidgetStatePropertyAll(
                      isCurrent
                          ? stageColor
                          : stageColor.withValues(alpha: 0.08),
                    ),
                    side: BorderSide(
                      color: isCurrent
                          ? stageColor
                          : stageColor.withValues(alpha: 0.3),
                    ),
                    onPressed: (isCurrent || _isStageTransitioning)
                        ? null
                        : () => _confirmStageTransition(
                              currentDoctor,
                              job,
                              currentAssociated,
                              stage,
                            ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showStageSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? const Color(0xFFDC2626) : null,
        ),
      );
  }

  Future<void> _confirmStageTransition(Doctor doctor, Job job,
      AssociatedJob associated, String targetStage) async {
    if (_isStageTransitioning || associated.stage == targetStage) {
      return;
    }

    setState(() => _isStageTransitioning = true);
    try {
      final currentStage = associated.stage;
      bool dialogHandled = false;

      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Confirm Stage Transition',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current stage: $currentStage',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Selected stage: $targetStage',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _getStageColor(targetStage),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Do you want to continue with this stage transition?',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (dialogHandled) return;
                dialogHandled = true;
                Navigator.pop(ctx, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (dialogHandled) return;
                dialogHandled = true;
                Navigator.pop(ctx, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continue'),
            ),
          ],
        ),
      );

      if (shouldContinue == true && mounted) {
        await _handleStageTransition(doctor, job, associated, targetStage);
      }
    } finally {
      if (mounted) {
        setState(() => _isStageTransitioning = false);
      }
    }
  }

  Future<void> _handleStageTransition(Doctor doctor, Job job,
      AssociatedJob associated, String targetStage) async {
    if (associated.stage == targetStage) {
      return;
    }

    if (doctor.dnc && targetStage != 'Dropped') {
      _showStageSnackBar(
        'Stage transition rejected: ${doctor.name} is marked Do Not Contact (DNC). Only Dropped is permitted.',
        isError: true,
      );
      return;
    }

    // 1. Dropped requires mandatory reason
    if (targetStage == 'Dropped') {
      await _showDropReasonDialog(context, doctor, job, associated);
      return;
    }

    // 2. Joined requires prerequisites check
    if (targetStage == 'Joined') {
      if (!widget.state.canTransitionToJoined(associated)) {
        await _showPrerequisiteWarningDialog(context, associated);
        return;
      }
      await _showConfirmJoinedDialog(context, doctor, job, associated);
      return;
    }

    // 3. Shortlisted updates actual application status
    if (targetStage == 'Shortlisted') {
      bool shortlistHandled = false;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Shortlist Candidate?'),
          content: Text(
              'Hospital Desk will shortlist ${doctor.name} for ${job.title}. This updates the official status to SHORTLISTED.'),
          actions: [
            TextButton(
              onPressed: () {
                if (shortlistHandled) return;
                shortlistHandled = true;
                Navigator.pop(ctx, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (shortlistHandled) return;
                shortlistHandled = true;
                Navigator.pop(ctx, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Shortlist'),
            ),
          ],
        ),
      );

      if (confirmed == true && mounted) {
        final updated =
            widget.state.updateAssociatedJobStage(associated, 'Shortlisted');
        if (updated) {
          _showStageSnackBar(
              'Candidate shortlisted! Official status updated to SHORTLISTED.');
        } else {
          _showStageSnackBar(
            'Stage transition to Shortlisted was rejected.',
            isError: true,
          );
        }
      }
      return;
    }

    // 4. Tracking-only stages: Interview scheduled, Offer made, or others
    final updated =
        widget.state.updateAssociatedJobStage(associated, targetStage);
    if (mounted) {
      if (updated) {
        _showStageSnackBar('Stage updated to $targetStage (Tracking-only).');
      } else {
        _showStageSnackBar(
          'Stage transition to $targetStage was rejected.',
          isError: true,
        );
      }
    }
  }

  Future<void> _showPrerequisiteWarningDialog(
      BuildContext context, AssociatedJob associated) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_clock, color: Color(0xFFDC2626)),
            SizedBox(width: 8),
            Text('Prerequisites Not Met'),
          ],
        ),
        content: Text(
          'Candidate cannot be marked as "Joined" from stage "${associated.stage}".\n\n'
          'Prerequisite requirement: Candidate must have reached "Offer made", "Interview scheduled", or "Shortlisted" prior to joining.',
          style: const TextStyle(height: 1.4, fontSize: 13),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmJoinedDialog(BuildContext context, Doctor doctor,
      Job job, AssociatedJob associated) async {
    bool dialogHandled = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.celebration_outlined, color: Color(0xFF15803D)),
            SizedBox(width: 8),
            Text('Confirm Placement'),
          ],
        ),
        content: Text(
          'Confirm that ${doctor.name} has accepted the offer and officially joined ${job.hospital} as ${job.title}?\n\n'
          'This will update the official status to JOINED and resolve open follow-up tasks.',
          style: const TextStyle(height: 1.4, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (dialogHandled) return;
              dialogHandled = true;
              Navigator.pop(ctx, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (dialogHandled) return;
              dialogHandled = true;
              Navigator.pop(ctx, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF15803D),
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm Joined'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final updated =
          widget.state.updateAssociatedJobStage(associated, 'Joined');
      if (updated) {
        _showStageSnackBar(
            '🎉 Congratulations! Placement complete. ${doctor.name} joined ${job.hospital}.');
      } else {
        _showStageSnackBar(
          'Transition to Joined was rejected: prerequisites not met or doctor blocked.',
          isError: true,
        );
      }
    }
  }

  Future<void> _showDropReasonDialog(
      BuildContext context, Doctor doctor, Job job, AssociatedJob associated) {
    String selectedReason = _dropReasons.first;
    final customCtrl = TextEditingController();
    bool dialogHandled = false;

    return showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.remove_circle_outline, color: Color(0xFFDC2626)),
              SizedBox(width: 8),
              Text('Capture Drop Reason',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A mandatory drop reason is required to close this application on both Doctor Desk and Hospital Desk:',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedReason,
                  isExpanded: true,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _dropReasons
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r,
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedReason = val);
                    }
                  },
                ),
                if (selectedReason == 'Other reason') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: customCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Enter specific reason...',
                      isDense: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (dialogHandled) return;
                dialogHandled = true;
                Navigator.pop(ctx);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (dialogHandled) return;
                dialogHandled = true;
                final finalReason = selectedReason == 'Other reason'
                    ? (customCtrl.text.trim().isNotEmpty
                        ? customCtrl.text.trim()
                        : 'Custom reason not specified')
                    : selectedReason;

                final updated = widget.state.updateAssociatedJobStage(
                  associated,
                  'Dropped',
                  dropReason: finalReason,
                );
                Navigator.pop(ctx);
                if (updated) {
                  _showStageSnackBar(
                      'Application dropped. Reason recorded: $finalReason');
                } else {
                  _showStageSnackBar(
                    'Stage transition to Dropped was rejected.',
                    isError: true,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              child: const Text('Drop Application'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SECTION 4: TASKS
  // ==========================================
  Widget _buildTasksSection(Doctor doctor, Job job) {
    final tasks =
        widget.state.tasks.where((t) => t.doctorId == doctor.id).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.task_alt, size: 18, color: AppTheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Tasks & Action Items (${tasks.length})',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () => _showAddTaskSheet(context, doctor, job),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('Add Task', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              alignment: Alignment.center,
              child: const Text(
                'No pending tasks for this candidate/job.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
            )
          else
            ...tasks.map((task) => _buildTaskItem(task, job)),
        ],
      ),
    );
  }

  Widget _buildTaskItem(TaskItem task, Job job) {
    final isDoctorCall = task.text.toLowerCase().contains('doctor') ||
        task.text.toLowerCase().contains('call');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: task.done ? const Color(0xFFF8FAFC) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: task.done ? const Color(0xFFE2E8F0) : const Color(0xFFCBD5E1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Completion Checkbox
          Checkbox(
            value: task.done,
            onChanged: (val) {
              if (val == true) {
                widget.state.completeTask(task.id);
              }
            },
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            activeColor: AppTheme.primary,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Tag: Doctor call or General task
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDoctorCall
                            ? const Color(0xFFE0F2FE)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isDoctorCall ? 'Doctor Call' : 'General Task',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: isDoctorCall
                              ? const Color(0xFF0369A1)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Assigned Person Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Assigned: ${task.assignedTo}',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  task.text,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    decoration: task.done ? TextDecoration.lineThrough : null,
                    color:
                        task.done ? AppTheme.textMuted : AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.access_time,
                        size: 11, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      'Due: ${task.due}',
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context, Doctor doctor, Job job) {
    final titleCtrl = TextEditingController();
    String taskType = 'Doctor call';
    String assignedPerson = 'Doctor Desk (You)';
    DateTime dueDate = DateTime.now().add(const Duration(hours: 4));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Create Associated Task',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Task Description',
                  hintText: 'e.g. Call Dr. to discuss interview slot...',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),

              // Task Type: Doctor Call only
              const Text('Task Category:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Row(
                children: ['Doctor call'].map((type) {
                  final isSel = taskType == type;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(type),
                      selected: isSel,
                      onSelected: (val) {
                        if (val) setSheetState(() => taskType = type);
                      },
                      selectedColor: AppTheme.primary,
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : AppTheme.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),
              // Assigned Person
              const Text('Assigned Person:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: assignedPerson,
                decoration: InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                items: const [
                  'Doctor Desk (You)',
                ]
                    .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p, style: const TextStyle(fontSize: 12))))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setSheetState(() => assignedPerson = val);
                  }
                },
              ),

              const SizedBox(height: 12),
              // Due Date & Time
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Due Date & Time:',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                      Text(
                        '${dueDate.toLocal().toString().substring(0, 16)} IST',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: ctx,
                        initialDate: dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 90)),
                      );
                      if (pickedDate != null && ctx.mounted) {
                        final pickedTime = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.fromDateTime(dueDate),
                        );
                        if (pickedTime != null) {
                          setSheetState(() {
                            dueDate = DateTime(
                              pickedDate.year,
                              pickedDate.month,
                              pickedDate.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            );
                          });
                        }
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 14),
                    label: const Text('Change', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.trim().isNotEmpty) {
                    final assigned =
                        assignedPerson.contains('You') ? 'You' : job.hr;
                    widget.state.createTask(
                      doctor.id,
                      '[$taskType] ${titleCtrl.text.trim()}',
                      dueDate,
                      assignedTo: assigned,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Task created successfully.')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Save Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // SECTION 5: INTERNAL COMMENTS
  // ==========================================
  Widget _buildInternalCommentsSection(AssociatedJob associated) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_outline, size: 18, color: AppTheme.primary),
              const SizedBox(width: 6),
              Text(
                'Internal Comments (${associated.comments.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Security / Privacy Notice
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, size: 14, color: Color(0xFF475569)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Confidential internal notes — shared strictly between Doctor Desk and Hospital Desk. Never shared with candidate.',
                    style: TextStyle(fontSize: 10, color: Color(0xFF475569)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List comments
          if (associated.comments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No internal comments yet. Add notes for collaboration.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
            )
          else
            ...associated.comments.map((comment) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2EBE6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E7FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Internal Team Note',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF3730A3),
                              ),
                            ),
                          ),
                          const Text(
                            'Shared Desk',
                            style: TextStyle(
                                fontSize: 10, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        comment,
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textPrimary,
                            height: 1.4),
                      ),
                    ],
                  ),
                )),

          const SizedBox(height: 10),
          TextField(
            controller: _commentCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText:
                  'Add internal update for doctor desk or hospital desk...',
              isDense: true,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () {
                if (_commentCtrl.text.trim().isNotEmpty) {
                  widget.state.addComment(associated, _commentCtrl.text.trim());
                  _commentCtrl.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Internal comment added.')),
                  );
                }
              },
              icon: const Icon(Icons.send, size: 14),
              label: const Text('Post Internal Note'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION 6: SHARED CHRONOLOGICAL TIMELINE
  // ==========================================
  Widget _buildSharedTimelineSection(
      Doctor doctor, Job job, AssociatedJob associated) {
    final timelineEvents = _generateTimelineEvents(doctor, job, associated);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Shared Chronological Timeline',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${timelineEvents.length} events',
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF475569)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Unified audit trail showing doctor desk outreach and hospital desk progression.',
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 14),
          ...timelineEvents.map((event) => _buildTimelineTile(event)),
        ],
      ),
    );
  }

  Widget _buildTimelineTile(_TimelineEvent event) {
    final isDoctorDesk = event.desk.contains('Doctor Desk');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Icon Circle
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: event.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(event.icon, size: 16, color: event.color),
          ),
          const SizedBox(width: 10),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDoctorDesk
                            ? const Color(0xFFE0F2FE)
                            : const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        event.desk,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: isDoctorDesk
                              ? const Color(0xFF0369A1)
                              : const Color(0xFF6D28D9),
                        ),
                      ),
                    ),
                    Text(
                      event.timestamp,
                      style: const TextStyle(
                          fontSize: 10, color: AppTheme.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  event.title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  event.description,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textMuted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_TimelineEvent> _generateTimelineEvents(
      Doctor doctor, Job job, AssociatedJob associated) {
    final list = <_TimelineEvent>[];

    // 1. Initial vacancy creation
    list.add(_TimelineEvent(
      desk: 'Hospital Desk',
      title: 'Vacancy Published',
      description:
          '${job.hospital} published ${job.title} vacancy in ${job.place} (${job.salary}).',
      timestamp: 'Hospital Vacancy',
      icon: Icons.local_hospital_outlined,
      color: const Color(0xFF6366F1),
    ));

    // 2. Doctor candidate intake
    list.add(_TimelineEvent(
      desk: 'Doctor Desk',
      title: 'Doctor Candidate Profile',
      description:
          '${doctor.name} (${doctor.specialty}, ${doctor.experience}) qualified with status "${doctor.intent}".',
      timestamp: 'Intake Record',
      icon: Icons.person_search_outlined,
      color: AppTheme.primary,
    ));

    // 3. Application Association
    list.add(_TimelineEvent(
      desk: 'Doctor Desk',
      title: 'Candidate Associated to Vacancy',
      description:
          'Candidate consent verified. Application recorded with stage "${associated.stage}" (Official: ${associated.official ?? "None"}).',
      timestamp:
          '${associated.createdAt.toLocal().toString().substring(0, 16)} IST',
      icon: Icons.send_outlined,
      color: const Color(0xFF4F46E5),
    ));

    // 4. Calls logged for candidate
    for (final call
        in widget.state.calls.where((c) => c.doctorId == doctor.id)) {
      list.add(_TimelineEvent(
        desk: 'Doctor Desk',
        title: 'Call Outreach: ${call.outcome}',
        description:
            'Covered ${call.checkedPoints}/${call.totalPoints} talking points with candidate.',
        timestamp: '${call.date.toLocal().toString().substring(0, 16)} IST',
        icon: Icons.phone_in_talk_outlined,
        color: const Color(0xFF0284C7),
      ));
    }

    // 5. Notes recorded
    for (final note
        in widget.state.notes.where((n) => n.doctorId == doctor.id)) {
      list.add(_TimelineEvent(
        desk: 'Doctor Desk',
        title: 'Recruiter Note Recorded',
        description: note.text,
        timestamp: note.date,
        icon: Icons.notes_outlined,
        color: const Color(0xFF0D9488),
      ));
    }

    // 6. Stages: Shortlisted, Interview, Offer, Joined, Dropped
    if (associated.stage == 'Shortlisted' ||
        associated.official == 'SHORTLISTED') {
      list.add(_TimelineEvent(
        desk: 'Hospital Desk',
        title: 'Candidate Shortlisted',
        description:
            'Hospital recruitment team shortlisted candidate for clinical evaluation.',
        timestamp: 'Official Shortlist',
        icon: Icons.star_outlined,
        color: const Color(0xFFD97706),
      ));
    }

    if (associated.stage == 'Interview scheduled') {
      list.add(_TimelineEvent(
        desk: 'Shared Desk',
        title: 'Interview Scheduled',
        description:
            'Clinical interview coordinated between ${doctor.name} and ${job.hospital}.',
        timestamp: 'Tracking Stage',
        icon: Icons.event_available_outlined,
        color: const Color(0xFF7C3AED),
      ));
    }

    if (associated.stage == 'Offer made') {
      list.add(_TimelineEvent(
        desk: 'Hospital Desk',
        title: 'Formal Offer Extended',
        description:
            '${job.hospital} extended formal placement offer (${job.salary}).',
        timestamp: 'Tracking Stage',
        icon: Icons.card_giftcard_outlined,
        color: const Color(0xFF059669),
      ));
    }

    if (associated.stage == 'Joined') {
      list.add(_TimelineEvent(
        desk: 'Shared Desk',
        title: 'Doctor Joined Hospital',
        description:
            'Candidate officially onboarded as ${job.title} at ${job.hospital}.',
        timestamp: 'Placement Complete',
        icon: Icons.check_circle_outlined,
        color: const Color(0xFF15803D),
      ));
    }

    if (associated.stage == 'Dropped') {
      list.add(_TimelineEvent(
        desk: 'Shared Desk',
        title: 'Application Dropped',
        description:
            'Reason: ${associated.dropReason ?? "Dropped from active pipeline."}',
        timestamp: 'Closed',
        icon: Icons.cancel_outlined,
        color: const Color(0xFFDC2626),
      ));
    }

    return list;
  }

  // ==========================================
  // SECTION 7: CALLBACK REQUEST
  // ==========================================
  Widget _buildCallbackSection(Doctor doctor, Job job) {
    // Check if any callback task is pending
    final pendingCallbacks = widget.state.tasks.where((t) =>
        t.doctorId == doctor.id &&
        !t.done &&
        (t.followup || t.text.contains('Callback')));

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.phone_callback_outlined,
                      size: 18, color: AppTheme.primary),
                  SizedBox(width: 6),
                  Text(
                    'Callback Requests',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    _showScheduleCallbackDialog(context, doctor, job),
                icon: const Icon(Icons.add_call, size: 14),
                label: const Text('Request Callback',
                    style: TextStyle(fontSize: 11)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (pendingCallbacks.isEmpty)
            const Text(
              'No active callback requests. You can schedule a callback for Doctor Desk.',
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            )
          else
            ...pendingCallbacks.map((cb) => Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.alarm,
                          size: 16, color: Color(0xFF1D4ED8)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cb.text,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E3A8A)),
                            ),
                            Text(
                              'Due: ${cb.due} · Assigned: ${cb.assignedTo}',
                              style: const TextStyle(
                                  fontSize: 11, color: Color(0xFF3B82F6)),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check,
                            size: 18, color: Color(0xFF1D4ED8)),
                        tooltip: 'Mark Resolved',
                        onPressed: () => widget.state.completeTask(cb.id),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  void _showScheduleCallbackDialog(
      BuildContext context, Doctor doctor, Job job) {
    String selectedDesk = 'Doctor Desk';
    DateTime callbackTime = DateTime.now().add(const Duration(hours: 3));
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.phone_callback, color: AppTheme.primary),
              SizedBox(width: 8),
              Text('Schedule Callback',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Callback Contact & Desk:',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: selectedDesk,
                  decoration: InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: [
                    'Doctor Desk',
                  ]
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(
                              'Doctor (${doctor.name})',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedDesk = val);
                    }
                  },
                ),
                const SizedBox(height: 12),

                // Date & Time Picker
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Scheduled Time:',
                            style: TextStyle(
                                fontSize: 11, color: AppTheme.textMuted)),
                        Text(
                          '${callbackTime.toLocal().toString().substring(0, 16)} IST',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: ctx,
                          initialDate: callbackTime,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 30)),
                        );
                        if (pickedDate != null && ctx.mounted) {
                          final pickedTime = await showTimePicker(
                            context: ctx,
                            initialTime: TimeOfDay.fromDateTime(callbackTime),
                          );
                          if (pickedTime != null) {
                            setDialogState(() {
                              callbackTime = DateTime(
                                pickedDate.year,
                                pickedDate.month,
                                pickedDate.day,
                                pickedTime.hour,
                                pickedTime.minute,
                              );
                            });
                          }
                        }
                      },
                      icon: const Icon(Icons.edit_calendar, size: 14),
                      label:
                          const Text('Change', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Discussion Topic / Note',
                    hintText: 'e.g. Discuss salary terms & duty hours...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final success = widget.state.scheduleCallback(
                  doctor: doctor,
                  job: job,
                  callbackTime: callbackTime,
                  desk: selectedDesk,
                  note: noteCtrl.text.trim(),
                );
                if (success) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Callback scheduled successfully.')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cannot schedule callback in the past.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Callback'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HELPER WIDGETS
  // ==========================================
  Widget _buildInfoRow(String label, String value,
      {bool isHighlight = false, Color? highlightColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
                color: isHighlight
                    ? (highlightColor ?? AppTheme.primary)
                    : AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStageColor(String stage) {
    switch (stage) {
      case 'Interested':
        return const Color(0xFF2563EB); // Blue
      case 'Applied':
        return const Color(0xFF4F46E5); // Indigo
      case 'Shortlisted':
        return const Color(0xFFD97706); // Amber / Gold
      case 'Interview scheduled':
        return const Color(0xFF7C3AED); // Purple
      case 'Offer made':
        return const Color(0xFF059669); // Emerald
      case 'Joined':
        return const Color(0xFF15803D); // Green
      case 'Dropped':
        return const Color(0xFFDC2626); // Red
      default:
        return const Color(0xFF64748B); // Slate
    }
  }

  IconData _getStageIcon(String stage) {
    switch (stage) {
      case 'Interested':
        return Icons.thumb_up_outlined;
      case 'Applied':
        return Icons.send_outlined;
      case 'Shortlisted':
        return Icons.star_outlined;
      case 'Interview scheduled':
        return Icons.event_outlined;
      case 'Offer made':
        return Icons.card_giftcard_outlined;
      case 'Joined':
        return Icons.check_circle_outlined;
      case 'Dropped':
        return Icons.cancel_outlined;
      default:
        return Icons.adjust;
    }
  }
}

class _TimelineEvent {
  final String desk;
  final String title;
  final String description;
  final String timestamp;
  final IconData icon;
  final Color color;

  _TimelineEvent({
    required this.desk,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.icon,
    required this.color,
  });
}
