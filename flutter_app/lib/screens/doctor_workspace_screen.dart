import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../models/job.dart';
import '../state/app_state.dart';
import '../widgets/breadcrumbs_bar.dart';
import '../widgets/candidate_stepper.dart';
import '../data/seed_data.dart';

class DoctorWorkspaceScreen extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const DoctorWorkspaceScreen({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumbs
          BreadcrumbsBar(
            doctor: doctor,
            isInCall: false,
            onHome: () => state.selectDoctor(null),
          ),

          // 5-Phase Candidate Stepper
          CandidateStepper(doctor: doctor, state: state),

          // Back Button
          GestureDetector(
            onTap: () => state.selectDoctor(null),
            child: const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                '← All doctors',
                style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),

          // Hero Profile Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFFE8F0E9),
                  child: Text(
                    doctor.initials,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF456A54)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: doctor.candidate
                                  ? AppTheme.tagGreenBg
                                  : AppTheme.tagGrayBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              doctor.candidate ? 'CANDIDATE' : 'DOCTOR',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: doctor.candidate
                                    ? AppTheme.tagGreenText
                                    : AppTheme.tagGrayText,
                              ),
                            ),
                          ),
                          if (doctor.dnc) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.tagRedBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('DO NOT CALL',
                                  style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.tagRedText)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.name,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary),
                      ),
                      Text(
                        '${doctor.specialty} · ${doctor.place}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: doctor.dnc ? null : state.startCall,
                  icon: const Icon(Icons.phone, size: 16),
                  label: const Text('Prepare call'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Workspace Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  ['Overview', 'Jobs', 'Applications', 'History'].map((t) {
                final active = state.activeWorkspaceTab == t;
                final count = t == 'Applications'
                    ? ' (${state.associatedFor(doctor.id).length})'
                    : '';
                return GestureDetector(
                  onTap: () => state.setWorkspaceTab(t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: active ? AppTheme.primary : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: Text(
                      '$t$count',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? AppTheme.primary : AppTheme.textMuted,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Tab Content
          if (state.activeWorkspaceTab == 'Overview')
            _buildOverviewTab(context)
          else if (state.activeWorkspaceTab == 'Jobs')
            _buildJobsTab(context)
          else if (state.activeWorkspaceTab == 'Applications')
            _buildApplicationsTab(context)
          else
            _buildHistoryTab(context),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context) {
    final associated = state.associatedFor(doctor.id);
    final tasks =
        state.tasks.where((t) => t.doctorId == doctor.id && !t.done).toList();
    final recommendedJobs =
        state.jobs.where((j) => j.specialty == doctor.specialty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Doctor at a glance Panel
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
              const Text('Doctor at a glance',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Current intent',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.tagGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(doctor.intent,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.tagGreenText)),
              ),
              const SizedBox(height: 14),
              _buildRow('Experience', doctor.experience),
              _buildRow('Preferred locations', doctor.preference),
              _buildRow('Owner', doctor.owner),
              _buildRow('Contact', 'Demo contact · no real number'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Associated Jobs Panel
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Associated jobs',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  GestureDetector(
                    onTap: () => state.setWorkspaceTab('Applications'),
                    child: const Text('View all →',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (associated.isEmpty)
                const Text('No applications or details requests yet.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted))
              else
                ...associated.map((a) {
                  final j = state.jobs.firstWhere((job) => job.id == a.jobId);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(j.title,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    subtitle: Text('${j.hospital} · ${j.place}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textMuted)),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: AppTheme.tagGreenBg,
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(a.stage,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.tagGreenText)),
                    ),
                    onTap: () => state.selectJob(j),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Next Steps Panel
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
              const Text('Next steps',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              if (tasks.isEmpty)
                const Text('All clear. No open tasks here.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted))
              else
                ...tasks.map((t) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: IconButton(
                        icon: const Icon(Icons.circle_outlined,
                            color: AppTheme.primary),
                        onPressed: () => state.completeTask(t.id),
                      ),
                      title: Text(t.text,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: t.due == 'Overdue'
                              ? AppTheme.tagRedBg
                              : AppTheme.tagGrayBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(t.due,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: t.due == 'Overdue'
                                    ? AppTheme.tagRedText
                                    : AppTheme.tagGrayText)),
                      ),
                    )),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed:
                    doctor.dnc ? null : () => _showAddTaskDialog(context),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('+ Add a task'),
                style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Recommended Jobs
        Text(
            'Recommended for ${doctor.name.split(' ').length > 1 ? doctor.name.split(' ')[1] : doctor.name}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...recommendedJobs.map((j) => _buildJobCard(j)),
      ],
    );
  }

  Widget _buildJobsTab(BuildContext context) {
    final jobs = state.filteredJobsFor(doctor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Mode Chips & District Selector
        Row(
          children: [
            ChoiceChip(
              label: const Text('Recommended'),
              selected: state.jobMode == 'Recommended',
              selectedColor: AppTheme.primary,
              labelStyle: TextStyle(
                color: state.jobMode == 'Recommended'
                    ? Colors.white
                    : AppTheme.textPrimary,
                fontSize: 12,
              ),
              onSelected: (_) => state.setJobMode('Recommended'),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Search all jobs'),
              selected: state.jobMode == 'Search all jobs',
              selectedColor: AppTheme.primary,
              labelStyle: TextStyle(
                color: state.jobMode == 'Search all jobs'
                    ? Colors.white
                    : AppTheme.textPrimary,
                fontSize: 12,
              ),
              onSelected: (_) => state.setJobMode('Search all jobs'),
            ),
            const SizedBox(width: 8),
            ActionChip(
              label: Text(
                'Location${state.selectedDistricts.isNotEmpty ? ' (${state.selectedDistricts.length})' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  color: state.districtMenuOpen
                      ? AppTheme.primary
                      : AppTheme.textPrimary,
                  fontWeight: state.selectedDistricts.isNotEmpty
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
              onPressed: state.toggleDistrictMenu,
            ),
          ],
        ),

        // Search Jobs Input
        const SizedBox(height: 12),
        TextField(
          onChanged: state.setJobSearch,
          decoration: InputDecoration(
            hintText: 'Search title, hospital, location or job code',
            prefixIcon: const Icon(Icons.search, size: 20),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
          ),
        ),

        // District Menu (Kerala)
        if (state.districtMenuOpen) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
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
                    const Text('KERALA DISTRICTS',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textMuted)),
                    TextButton(
                        onPressed: state.clearDistricts,
                        child: const Text('Clear',
                            style: TextStyle(fontSize: 11))),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: SeedData.keralaDistricts.map((d) {
                    final selected = state.selectedDistricts.contains(d);
                    return FilterChip(
                      label: Text(d, style: const TextStyle(fontSize: 11)),
                      selected: selected,
                      selectedColor: const Color(0xFFDFF5EE),
                      onSelected: (_) => state.toggleDistrict(d),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        Text(
          '${jobs.length} ${jobs.length == 1 ? 'vacancy' : 'vacancies'} ${state.selectedDistricts.isNotEmpty ? 'in selected districts' : 'across all districts'}',
          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 12),

        if (jobs.isEmpty)
          const Text('No matching vacancies. Try Search all jobs.',
              style: TextStyle(color: AppTheme.textMuted))
        else
          ...jobs.map((j) => _buildJobCard(j)),
      ],
    );
  }

  Widget _buildJobCard(Job j) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: j.elite ? AppTheme.tagGoldBg : AppTheme.tagGrayBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  j.elite ? '✦ ELITE' : 'OPEN VACANCY',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color:
                        j.elite ? AppTheme.tagGoldText : AppTheme.tagGrayText,
                  ),
                ),
              ),
              Text(
                j.specialty == doctor.specialty
                    ? '${j.score}% match'
                    : 'Explore',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(j.title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('${j.hospital}\n⌖ ${j.place} · Full time',
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          const SizedBox(height: 8),
          Text(j.salary,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => state.selectJob(j),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(40),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('View job details ↗'),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationsTab(BuildContext context) {
    final associated = state.associatedFor(doctor.id);
    if (associated.isEmpty) {
      return const Text('No applications recorded yet.',
          style: TextStyle(color: AppTheme.textMuted));
    }
    return Column(
      children: associated.map((a) {
        final j = state.jobs.firstWhere((job) => job.id == a.jobId);
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(j.title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${j.hospital} · ${j.place}'),
            trailing: Chip(
              label: Text(a.stage,
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700)),
              backgroundColor: AppTheme.tagGreenBg,
            ),
            onTap: () => state.selectJob(j),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHistoryTab(BuildContext context) {
    final notes = state.notes.where((n) => n.doctorId == doctor.id).toList();
    final calls = state.calls.where((c) => c.doctorId == doctor.id).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              const Text('Already on file',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              if (notes.isEmpty)
                const Text('No conversations recorded yet.',
                    style: TextStyle(color: AppTheme.textMuted))
              else
                ...notes.map((n) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.date,
                              style: const TextStyle(
                                  fontSize: 10, color: AppTheme.textMuted)),
                          const SizedBox(height: 2),
                          Text(n.text, style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 16),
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
              const Text('Call history',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              if (calls.isEmpty)
                const Text('No saved calls.',
                    style: TextStyle(color: AppTheme.textMuted))
              else
                ...calls.map((c) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(c.outcome,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text('${c.date.toLocal()} IST',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textMuted)),
                      trailing: Text(
                          '${c.checkedPoints}/${c.totalPoints} points',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.primary)),
                    )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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

  void _showAddTaskDialog(BuildContext context) {
    final textCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add a task'),
        content: TextField(
          controller: textCtrl,
          decoration: const InputDecoration(
              hintText: 'What is the next step for this doctor?'),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (textCtrl.text.trim().isNotEmpty) {
                state.createTask(doctor.id, textCtrl.text.trim(),
                    DateTime.now().add(const Duration(days: 1)));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
