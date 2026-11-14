import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class WorkflowGuideScreen extends StatelessWidget {
  final AppState state;

  const WorkflowGuideScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Recruitment Workflow Architecture',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary),
                ),
                SizedBox(height: 6),
                Text(
                  'Step-by-step lifecycle guiding medical recruiters from candidate discovery to placement and scheduled outreach.',
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.textMuted, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildStepCard(
            num: '1',
            title: 'Phase 1: Candidate Triage & Qualification',
            desc:
                'Filter doctors by ownership (Mine vs Unclaimed), follow-up urgency, specialty, or location. Assess intent (Actively looking / Passively looking) and experience. DNC (Do Not Call) safeguards automatically block unconsented interactions.',
            btnText: 'Open Candidates Screen →',
            onTap: () => state.setNavIndex(0),
          ),
          const SizedBox(height: 12),
          _buildStepCard(
            num: '2',
            title: 'Phase 2: Structured Call Preparation & Script Compliance',
            desc:
                'Launch the guided Call Workspace. Verify conversation convenience, explore current role & availability, and work through the 5-point talking points checklist. Live call notes are auto-saved to candidate scratchpad.',
            btnText: 'Open Calls Queue →',
            onTap: () => state.setNavIndex(2),
          ),
          const SizedBox(height: 12),
          _buildStepCard(
            num: '3',
            title: 'Phase 3: Kerala District Vacancy Matching',
            desc:
                'Correlate doctor specialty with open hospital positions across 14 Kerala districts (Ernakulam/Kochi, Thrissur, Kottayam, Kozhikode, Kannur, etc.). Review dynamic match scores (%) and compensation bands.',
            btnText: 'Explore Jobs (Dr. Ananya) →',
            onTap: () {
              final doc = state.doctors.firstWhere((d) => d.id == 'd1');
              state.selectDoctor(doc, targetTab: 'Jobs');
            },
          ),
          const SizedBox(height: 12),
          _buildStepCard(
            num: '4',
            title: 'Phase 4: Candidate Consent & Simulated Placement',
            desc:
                'Before submission, verify explicit candidate consent ("The doctor agreed to this action"). Choose between "Simulate apply on behalf" (official status NEW) or "Simulate request details" (exclusive to Elite vacancies). Track stages from Interview Scheduled to Offer Made.',
            btnText: 'View Placement Action Sample →',
            onTap: () {
              final doc = state.doctors.firstWhere((d) => d.id == 'd1');
              final job = state.jobs.firstWhere((j) => j.id == 'j1');
              state.selectDoctor(doc, targetJob: job);
            },
          ),
          const SizedBox(height: 12),
          _buildStepCard(
            num: '5',
            title: 'Phase 5: Automated Task Follow-ups & Team Notes',
            desc:
                'If candidate requests "Call back later", enforce future IST datetime selection. The system auto-generates a linked Task and Outreach item. Completing tasks automatically marks linked outreach entries resolved.',
            btnText: 'Open Tasks Screen →',
            onTap: () => state.setNavIndex(1),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildStepCard({
    required String num,
    required String title,
    required String desc,
    required String btnText,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                num,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 4),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted, height: 1.4)),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      btnText,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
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
}
