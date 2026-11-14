import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../models/job.dart';
import '../models/associated_job.dart';
import '../state/app_state.dart';
import '../widgets/breadcrumbs_bar.dart';

class JobDetailsScreen extends StatefulWidget {
  final Doctor doctor;
  final Job job;
  final AppState state;

  const JobDetailsScreen({
    super.key,
    required this.doctor,
    required this.job,
    required this.state,
  });

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  bool _consentChecked = false;
  final TextEditingController _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final doctor = widget.doctor;
    final job = widget.job;
    final associated =
        state.associatedFor(doctor.id).cast<AssociatedJob?>().firstWhere(
              (a) => a?.jobId == job.id,
              orElse: () => null,
            );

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

          // Back Button
          GestureDetector(
            onTap: () => state.selectJob(null),
            child: const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                '← Back to candidate workspace',
                style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),

          // Job Heading Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${job.id.toUpperCase()} · ${job.elite ? 'ELITE VACANCY' : 'VACANCY'}',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted,
                          letterSpacing: 1),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            job.open ? AppTheme.tagGreenBg : AppTheme.tagGrayBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        job.open ? 'Open' : 'Closed',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: job.open
                                ? AppTheme.tagGreenText
                                : AppTheme.tagGrayText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(job.title,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text('${job.hospital} · ${job.place}',
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // About Opportunity Panel
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('About the opportunity',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(job.description,
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.textMuted, height: 1.5)),
                const SizedBox(height: 14),
                Text(job.salary,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary)),
                const SizedBox(height: 14),
                _buildRow('Specialty', job.specialty),
                _buildRow('Employment', 'Full time'),
                _buildRow('HR contact', job.hr),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action Card (Consent & Apply / Request Details)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('For ${doctor.name}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  associated != null
                      ? 'This job is already associated with the doctor.'
                      : 'Viewing this vacancy does not create a candidate record.',
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                if (doctor.dnc) ...[
                  const SizedBox(height: 8),
                  const Text('Do not call: all placement actions are blocked.',
                      style: TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _consentChecked,
                  onChanged: doctor.dnc
                      ? null
                      : (v) => setState(() => _consentChecked = v ?? false),
                  title: const Text('The doctor agreed to this action.',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: (!doctor.dnc &&
                          job.open &&
                          associated?.official == null &&
                          _consentChecked)
                      ? () {
                          state.simulateApply(doctor, job, _consentChecked);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Demo application saved.')),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Simulate apply on behalf'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: (!doctor.dnc &&
                          job.open &&
                          job.elite &&
                          associated == null &&
                          _consentChecked)
                      ? () {
                          state.simulateRequestDetails(
                              doctor, job, _consentChecked);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Demo details request saved.')),
                          );
                        }
                      : null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Simulate request details'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Associated Job Tracking & Internal Comments
          if (associated != null)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Shared Associated Job · ${associated.id.toUpperCase()}',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  _buildRow('Recruiter stage', associated.stage),
                  _buildRow('Official status',
                      associated.official ?? 'No application'),
                  const SizedBox(height: 14),

                  // Permitted Tracking Stage Dropdown
                  const Text('Update tracking stage',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    initialValue: [
                      'Interview scheduled',
                      'Offer made',
                      'Application Withdrawn'
                    ].contains(associated.stage)
                        ? associated.stage
                        : null,
                    hint: const Text('Choose permitted tracking stage',
                        style: TextStyle(fontSize: 12)),
                    items: [
                      'Interview scheduled',
                      'Offer made',
                      'Application Withdrawn'
                    ]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null)
                        state.updateTrackingStage(associated, val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Internal Comments
                  const Text('Team comments',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (associated.comments.isEmpty)
                    const Text('No comments yet.',
                        style:
                            TextStyle(fontSize: 12, color: AppTheme.textMuted))
                  else
                    ...associated.comments.map((c) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(c, style: const TextStyle(fontSize: 12)),
                        )),

                  const SizedBox(height: 8),
                  TextField(
                    controller: _commentCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Update for your team',
                      isDense: true,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (_commentCtrl.text.trim().isNotEmpty) {
                        state.addComment(associated, _commentCtrl.text);
                        _commentCtrl.clear();
                      }
                    },
                    child: const Text('Save comment'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          Text(value,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
