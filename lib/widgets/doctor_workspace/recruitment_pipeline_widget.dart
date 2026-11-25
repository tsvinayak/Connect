import 'package:flutter/material.dart';
import '../../models/associated_job.dart';
import '../../models/doctor.dart';
import '../../models/job.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class RecruitmentPipelineWidget extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const RecruitmentPipelineWidget({
    super.key,
    required this.doctor,
    required this.state,
  });

  static const List<String> pipelineStages = [
    'Interested',
    'Applied',
    'Shortlisted',
    'Interview scheduled',
    'Offer made',
    'Joined',
    'Dropped',
    'Application Withdrawn',
  ];

  @override
  Widget build(BuildContext context) {
    final associated = state.associatedFor(doctor.id);

    if (associated.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F4F0),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.assignment_outlined,
                  size: 24, color: AppTheme.primary),
            ),
            const SizedBox(height: 14),
            const Text(
              'No active applications',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This candidate has not been associated with any vacancies yet. Match them with open roles.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => state.setWorkspaceTab('Jobs'),
              icon: const Icon(Icons.work_outline, size: 16),
              label: const Text('Explore Opportunities'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${associated.length} ${associated.length == 1 ? 'Application' : 'Applications'} in Pipeline',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            TextButton.icon(
              onPressed: () => state.setWorkspaceTab('Jobs'),
              icon: const Icon(Icons.add, size: 14),
              label:
                  const Text('Match New Job', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...associated.map((a) {
          final job = state.jobs
              .cast<Job?>()
              .firstWhere((j) => j?.id == a.jobId, orElse: () => null);

          if (job == null) return const SizedBox.shrink();

          return _buildApplicationCard(context, a, job);
        }),
      ],
    );
  }

  Widget _buildApplicationCard(
      BuildContext context, AssociatedJob assoc, Job job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
          // Header: Badges & Job Match
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 6,
                children: [
                  if (job.elite)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.tagGoldBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '✦ ELITE',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.tagGoldText,
                        ),
                      ),
                    ),
                  if (assoc.official != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.tagGreenBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        assoc.official!,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.tagGreenText,
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                '${job.score}% match',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Job Title & Hospital
          Text(
            job.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${job.hospital} · ${job.place}',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 12),

          // Pipeline Stage Stepper / Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FBFA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2EBE6)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timeline,
                        size: 16, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    const Text(
                      'Stage: ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.tagGreenBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        assoc.stage,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.tagGreenText,
                        ),
                      ),
                    ),
                  ],
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.edit_outlined,
                      size: 16, color: AppTheme.primary),
                  tooltip: 'Update stage',
                  onSelected: (newStage) {
                    state.updateTrackingStage(assoc, newStage);
                  },
                  itemBuilder: (context) => pipelineStages.map((stage) {
                    final selected = assoc.stage == stage;
                    return PopupMenuItem<String>(
                      value: stage,
                      child: Row(
                        children: [
                          if (selected)
                            const Icon(Icons.check,
                                size: 16, color: AppTheme.primary)
                          else
                            const SizedBox(width: 16),
                          const SizedBox(width: 8),
                          Text(stage,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.normal,
                                color: selected
                                    ? AppTheme.primary
                                    : AppTheme.textPrimary,
                              )),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Comments / Recruiter Notes on this application
          if (assoc.comments.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                'Notes (${assoc.comments.length}):',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted),
              ),
            ),
            const SizedBox(height: 4),
            ...assoc.comments.map((c) => Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ',
                          style: TextStyle(
                              color: AppTheme.textMuted, fontSize: 12)),
                      Expanded(
                        child: Text(
                          c,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                )),
          ],

          const SizedBox(height: 12),
          // Actions: Add Comment & View Job
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => _showAddCommentDialog(context, assoc),
                icon: const Icon(Icons.add_comment_outlined, size: 14),
                label: const Text('Add note', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: Color(0xFFCDE4DC)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => state.selectAssociatedJob(assoc),
                icon: const Icon(Icons.arrow_outward, size: 14),
                label: const Text('Associated Workspace',
                    style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddCommentDialog(BuildContext context, AssociatedJob assoc) {
    showDialog(
      context: context,
      builder: (ctx) => _AddCommentDialog(
        assoc: assoc,
        onSave: (comment) => state.addComment(assoc, comment),
      ),
    );
  }
}

class _AddCommentDialog extends StatefulWidget {
  final AssociatedJob assoc;
  final void Function(String comment) onSave;

  const _AddCommentDialog({
    required this.assoc,
    required this.onSave,
  });

  @override
  State<_AddCommentDialog> createState() => _AddCommentDialogState();
}

class _AddCommentDialogState extends State<_AddCommentDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Add note to application',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'e.g. Doctor agreed to interview on Friday...',
          border: OutlineInputBorder(),
        ),
        maxLines: 3,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_controller.text.trim().isNotEmpty) {
              widget.onSave(_controller.text.trim());
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
