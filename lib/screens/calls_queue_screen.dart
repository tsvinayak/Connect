import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class CallsQueueScreen extends StatefulWidget {
  final AppState state;

  const CallsQueueScreen({super.key, required this.state});

  @override
  State<CallsQueueScreen> createState() => _CallsQueueScreenState();
}

class _CallsQueueScreenState extends State<CallsQueueScreen> {
  int _selectedTab = 0; // 0: Doctor calls, 1: Hospital HR calls

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final doctors = state.doctors.where((d) => !d.dnc).toList();
    final associated = state.associatedJobs
        .where((a) =>
            !['Joined', 'Dropped', 'Application Withdrawn'].contains(a.stage))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Segment Selector: Doctor calls | Hospital HR calls
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedTab = 0),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _selectedTab == 0
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: _selectedTab == 0
                            ? const [
                                BoxShadow(
                                  color: Color(0x10000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        'Doctor calls',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: _selectedTab == 0
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: _selectedTab == 0
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedTab = 1),
                    borderRadius: BorderRadius.circular(9),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _selectedTab == 1
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: _selectedTab == 1
                            ? const [
                                BoxShadow(
                                  color: Color(0x10000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        'Hospital HR calls',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: _selectedTab == 1
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: _selectedTab == 1
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_selectedTab == 0) ...[
            // 1. Doctor Calls Queue
            Container(
              padding: const EdgeInsets.all(18),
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
                      const Text(
                        'Doctor call queue',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${doctors.length} ready',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0284C7),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: doctors.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppTheme.divider),
                    itemBuilder: (context, i) {
                      final d = doctors[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                        title: Text(d.name,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        subtitle: Text('${d.specialty} · ${d.due}',
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textMuted)),
                        trailing: TextButton(
                          onPressed: () {
                            state.selectDoctor(d);
                            state.startCall();
                          },
                          child: const Text('Prepare →',
                              style: TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w700)),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ] else ...[
            // 2. Hospital HR Calls
            Container(
              padding: const EdgeInsets.all(18),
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
                      const Text(
                        'Hospital HR outreach',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${associated.length} active',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (associated.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No active hospital applications in progress',
                          style: TextStyle(
                              fontSize: 12.5, color: AppTheme.textMuted),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: associated.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, color: AppTheme.divider),
                      itemBuilder: (context, i) {
                        final a = associated[i];
                        final doc = state.doctors.firstWhere(
                            (d) => d.id == a.doctorId,
                            orElse: () => state.doctors.first);
                        final job = state.jobs.firstWhere(
                            (j) => j.id == a.jobId,
                            orElse: () => state.jobs.first);

                        return ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 4),
                          title: Text('${job.hospital} · ${job.hr}',
                              style: const TextStyle(
                                  fontSize: 13.5, fontWeight: FontWeight.w700)),
                          subtitle: Text(
                              '${job.title} · Doctor: ${doc.name} · Stage: ${a.stage}',
                              style: const TextStyle(
                                  fontSize: 11.5, color: AppTheme.textMuted)),
                          trailing: TextButton(
                            onPressed: () {
                              state.selectDoctor(doc);
                              state.selectAssociatedJob(a);
                            },
                            child: const Text('Open Desk →',
                                style: TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w700)),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
