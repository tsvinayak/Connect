import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/job.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/breadcrumbs_bar.dart';
import '../widgets/candidate_stepper.dart';
import '../widgets/doctor_workspace/activity_timeline_widget.dart';
import '../widgets/doctor_workspace/add_task_dialog.dart';
import '../widgets/doctor_workspace/candidate_stats_section.dart';
import '../widgets/doctor_workspace/doctor_hero_card.dart';
import '../widgets/doctor_workspace/opportunity_card.dart';
import '../widgets/doctor_workspace/opportunity_list_section.dart';
import '../widgets/doctor_workspace/priority_actions_widget.dart';
import '../widgets/doctor_workspace/professional_summary_card.dart';
import '../widgets/doctor_workspace/recruiter_insights_card.dart';
import '../widgets/doctor_workspace/recruitment_pipeline_widget.dart';
import '../widgets/doctor_workspace/smart_tasks_widget.dart';
import '../widgets/doctor_workspace/sticky_action_bar.dart';
import '../widgets/doctor_workspace/workspace_tabs.dart';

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
    // Resolve dynamic doctor state so mutations (e.g. status, DNC) react immediately
    final currentDoc = state.doctors.firstWhere(
      (d) => d.id == doctor.id,
      orElse: () => doctor,
    );

    return Column(
      children: [
        // Mobile single-column scrollable workspace body
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // 1. Mobile Navigation: Integrated Breadcrumbs Bar
                    BreadcrumbsBar(
                      doctor: currentDoc,
                      isInCall: false,
                      onHome: () => state.selectDoctor(null),
                    ),

                    // 2. Compact & Collapsible 5-Phase Candidate Stepper
                    CandidateStepper(doctor: currentDoc, state: state),

                    // 3. Enhanced Doctor Hero Card (Name, Specialty, Contact, Preferences, Call action)
                    DoctorHeroCard(doctor: currentDoc, state: state),
                    const SizedBox(height: 12),

                    // 4. Actionable Next-Step Card (Immediate Focus above tabs)
                    PriorityActionsWidget(
                      doctor: currentDoc,
                      state: state,
                      onAddTask: () => _openAddTaskDialog(context, currentDoc),
                    ),

                    // 5. Mobile Workspace Tabs: Doctor Overview · Jobs · Activity
                    WorkspaceTabs(doctor: currentDoc, state: state),

                    // 6. Selected Tab Content
                    _buildActiveTabContent(context, currentDoc),

                    const SizedBox(height: 16),
                  ]),
                ),
              ),
            ],
          ),
        ),

        // 7. Sticky Action Bar (Direct Contact Actions & DNC Enforcement)
        StickyActionBar(
          doctor: currentDoc,
          state: state,
          onAddTask: () => _openAddTaskDialog(context, currentDoc),
        ),
      ],
    );
  }

  Widget _buildActiveTabContent(BuildContext context, Doctor doc) {
    switch (state.activeWorkspaceTab) {
      case 'Jobs':
        return OpportunityListSection(doctor: doc, state: state);
      case 'History':
        return ActivityTimelineWidget(doctor: doc, state: state);
      case 'Applications':
        return RecruitmentPipelineWidget(doctor: doc, state: state);
      case 'Overview':
      default:
        return _buildOverviewContent(context, doc);
    }
  }

  Widget _buildOverviewContent(BuildContext context, Doctor doc) {
    // Sort matching jobs by match score descending
    final matchingJobs = state.jobs
        .where((j) => j.specialty == doc.specialty)
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Secondary KPI metrics (Applications, Active Jobs, Calls Logged, Open Tasks)
        CandidateStatsSection(doctor: doc, state: state),

        // Recruiter Insights (Rule-based from structured data)
        RecruiterInsightsCard(doctor: doc, state: state),

        // Professional Summary Card (Experience, Preferences, Intent, Owner, Contact)
        ProfessionalSummaryCard(doctor: doc),

        // Associated Applications in Pipeline
        RecruitmentPipelineWidget(doctor: doc, state: state),
        const SizedBox(height: 14),

        // Tasks & Follow-ups
        SmartTasksWidget(
          doctor: doc,
          state: state,
          onAddTask: () => _openAddTaskDialog(context, doc),
        ),

        // Matching Vacancies Preview
        if (matchingJobs.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Top Matches (${matchingJobs.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () => state.setWorkspaceTab('Jobs'),
                child: Text(
                  'View all ${matchingJobs.length} vacancies →',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...matchingJobs.take(2).map((Job j) => OpportunityCard(
                job: j,
                doctor: doc,
                state: state,
              )),
        ],
      ],
    );
  }

  void _openAddTaskDialog(BuildContext context, Doctor doc) {
    AddTaskDialog.show(
      context: context,
      doctor: doc,
      onSave: (title, dueAt) {
        state.createTask(doc.id, title, dueAt);
      },
    );
  }
}
