import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/state/app_state.dart';

void main() {
  group('AppState & Recruiter Workflow Tests', () {
    late AppState state;

    setUp(() {
      state = AppState();
    });

    test('Initial Seed Data Loaded Correctly', () {
      expect(state.doctors.length, 6);
      expect(state.jobs.length, 6);
      expect(state.associatedJobs.length, 6);
      expect(state.tasks.length, 3);
      expect(state.candidateCount, 5);
      expect(state.openFollowUpCount, 3);
    });

    test(
        'Recruitment Command Center & Priority Queue KPIs Calculate Accurately',
        () {
      // Real KPI calculations directly from seed data
      expect(state.callsDueTodayCount, 2); // d1 and d6
      expect(state.followUpsDueCount, 3); // 3 uncompleted tasks
      expect(state.hotLeadsCount, 3); // d1, d3, d6
      expect(state.activeApplicationsCount, 6);
      expect(state.unclaimedCount, 3); // d2, d4, d6
      expect(state.newCandidatesCount, 1); // d4
    });

    test('Doctor Filters & Extended Recruiter Chips Work Correctly', () {
      // Mine
      state.setOwnershipFilter('Mine');
      expect(state.filteredDoctors.every((d) => d.owner == 'You'), true);

      // Unclaimed
      state.setOwnershipFilter('Unclaimed');
      expect(state.filteredDoctors.every((d) => d.owner == 'Unclaimed'), true);
      expect(state.filteredDoctors.length, 3);

      // Follow-up due
      state.setOwnershipFilter('Follow-up due');
      expect(state.filteredDoctors.length, 3);

      // Calls due today
      state.setOwnershipFilter('Calls due today');
      expect(state.filteredDoctors.length, 2);
      expect(state.filteredDoctors.every((d) => d.due == 'Due today' && !d.dnc),
          true);

      // Hot leads
      state.setOwnershipFilter('Hot leads');
      expect(state.filteredDoctors.length, 3);
      expect(
          state.filteredDoctors
              .every((d) => d.intent == 'Actively looking' && !d.dnc),
          true);

      // Plus candidates
      state.setOwnershipFilter('Plus candidates');
      expect(state.filteredDoctors.length, 2);
      expect(state.filteredDoctors.every((d) => d.plus), true);

      // Do Not Call
      state.setOwnershipFilter('Do not call');
      expect(state.filteredDoctors.length, 1);
      expect(state.filteredDoctors.first.id, 'd5');

      // Search Query
      state.setOwnershipFilter('All doctors');
      state.setSearchQuery('Kochi');
      expect(state.filteredDoctors.length, 1);
      expect(state.filteredDoctors.first.id, 'd1');

      // Clear all filters
      state.clearAllFilters();
      expect(state.filterOwnership, 'All doctors');
      expect(state.candidateSearchQuery, '');
      expect(state.selectedSpecialty, 'All specialties');
      expect(state.onlyCandidates, false);
      expect(state.hasActiveFilters, false);
      expect(state.filteredDoctors.length, 6);
    });

    test('Real AI Match Score Calculation for Doctor Profiles', () {
      // Dr. Ananya Menon has j1 (96) and j2 (89) associated/matching -> returns 96
      final d1 = state.doctors.firstWhere((d) => d.id == 'd1');
      expect(state.topMatchScoreFor(d1), 96);

      // Dr. Rahul Nair in Cardiology -> j3 score is 94
      final d2 = state.doctors.firstWhere((d) => d.id == 'd2');
      expect(state.topMatchScoreFor(d2), 94);

      // Dr. Meera Thomas in Paediatrics -> j4 score is 97
      final d3 = state.doctors.firstWhere((d) => d.id == 'd3');
      expect(state.topMatchScoreFor(d3), 97);
    });

    test('Add Doctor from Recruiter Speed Dial', () {
      final initialCount = state.doctors.length;
      state.addDoctor(
        name: 'Dr. Vivek Sharma',
        specialty: 'Cardiology',
        place: 'Kollam, Kerala',
        experience: '9 years',
      );

      expect(state.doctors.length, initialCount + 1);
      final newDoc = state.doctors.first;
      expect(newDoc.name, 'Dr. Vivek Sharma');
      expect(newDoc.initials, 'VS');
      expect(newDoc.specialty, 'Cardiology');
      expect(newDoc.owner, 'You');
      expect(newDoc.candidate, false,
          reason: 'General Doctor creation must default to candidate = false');
    });

    test('Kerala District Matching', () {
      final doc =
          state.doctors.firstWhere((d) => d.id == 'd1'); // General Medicine
      final recommendedJobs = state.filteredJobsFor(doc);
      expect(recommendedJobs.every((j) => j.specialty == 'General Medicine'),
          true);

      state.toggleDistrict('Ernakulam');
      final ernakulamJobs = state.filteredJobsFor(doc);
      expect(
          ernakulamJobs.every((j) => j.effectiveDistrict == 'Ernakulam'), true);
    });

    test('DNC Protection Prevents Unconsented Actions', () {
      final dncDoc = state.doctors.firstWhere((d) => d.id == 'd5');
      expect(dncDoc.dnc, true);

      final job = state.jobs.first;
      final applied = state.simulateApply(dncDoc, job, true);
      expect(applied, false, reason: 'DNC doctors cannot be applied for');
    });

    test('Consent Requirement Enforced', () {
      final doc = state.doctors.firstWhere((d) => d.id == 'd1');
      final openJob = state.jobs.firstWhere((j) => j.id == 'j5'); // Westwood

      final applyWithoutConsent = state.simulateApply(doc, openJob, false);
      expect(applyWithoutConsent, false);

      final applyWithConsent = state.simulateApply(doc, openJob, true);
      expect(applyWithConsent, true);
    });

    test('Call Outcomes & Follow-up Task Creation', () {
      final doc = state.doctors.firstWhere((d) => d.id == 'd2'); // Unclaimed
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      state.saveCall(doc, 'Call back later', 'Doctor requested follow-up',
          {0, 1, 2}, tomorrow);

      expect(state.calls.length, 1);
      expect(doc.owner, 'You',
          reason: 'Calling unclaimed doctor claims ownership');
      expect(doc.due, 'Upcoming');

      // Verify task creation
      final task =
          state.tasks.firstWhere((t) => t.doctorId == doc.id && t.followup);
      expect(task.text.contains(doc.name), true);
      expect(task.done, false);
    });

    test('Hardware Back Navigation Unwinding (ansalAndroidBack)', () {
      // Step 1: Open Doctor Workspace
      final doc = state.doctors.first;
      state.selectDoctor(doc);
      expect(state.selectedDoctor, isNotNull);

      // Step 2: Open Job Details Screen
      final job = state.jobs.first;
      state.selectJob(job);
      expect(state.selectedJob, isNotNull);

      // Back action 1: closes job
      expect(state.handleHardwareBack(), true);
      expect(state.selectedJob, isNull);
      expect(state.selectedDoctor, isNotNull);

      // Start call
      state.startCall();
      expect(state.isInCall, true);

      // Back action 2: closes call
      expect(state.handleHardwareBack(), true);
      expect(state.isInCall, false);
      expect(state.selectedDoctor, isNotNull);

      // Back action 3: closes doctor workspace
      expect(state.handleHardwareBack(), true);
      expect(state.selectedDoctor, isNull);

      // Change nav tab
      state.setNavIndex(2);
      expect(state.activeNavIndex, 2);

      // Back action 4: returns to candidates tab
      expect(state.handleHardwareBack(), true);
      expect(state.activeNavIndex, 0);

      // Back action 5: at root, returns false (triggers exit dialog)
      expect(state.handleHardwareBack(), false);
    });

    test('Associated Job Business Rules: Stages, Permissions & Prerequisites',
        () {
      final doc = state.doctors.firstWhere((d) => d.id == 'd1');
      final job = state.jobs.firstWhere((j) => j.id == 'j2'); // a2 in seed data

      final assoc =
          state.associatedFor(doc.id).firstWhere((a) => a.jobId == job.id);
      expect(assoc.stage, 'Applied');
      expect(assoc.official, 'NEW');

      // 1. Shortlisted updates actual official status to SHORTLISTED
      state.updateAssociatedJobStage(assoc, 'Shortlisted');
      expect(assoc.stage, 'Shortlisted');
      expect(assoc.official, 'SHORTLISTED');

      // 2. Interview scheduled is tracking-only (preserves official SHORTLISTED)
      state.updateAssociatedJobStage(assoc, 'Interview scheduled');
      expect(assoc.stage, 'Interview scheduled');
      expect(assoc.official, 'SHORTLISTED',
          reason: 'Interview scheduled must remain tracking-only');

      // 3. Offer made is tracking-only (preserves official SHORTLISTED)
      state.updateAssociatedJobStage(assoc, 'Offer made');
      expect(assoc.stage, 'Offer made');
      expect(assoc.official, 'SHORTLISTED',
          reason: 'Offer made must remain tracking-only');

      // 4. Joined respects prerequisites
      final d3 = state.doctors.firstWhere((d) => d.id == 'd3');
      final j4 = state.jobs.firstWhere((j) => j.id == 'j4');
      final assocInterested =
          state.associatedFor(d3.id).firstWhere((a) => a.jobId == j4.id);
      expect(assocInterested.stage, 'Interested');
      // Joining directly from Interested should fail prerequisite check
      final joinAttempt =
          state.updateAssociatedJobStage(assocInterested, 'Joined');
      expect(joinAttempt, false,
          reason: 'Cannot transition to Joined from Interested');
      expect(assocInterested.stage, 'Interested');

      // Joining from Offer made succeeds
      final validJoin = state.updateAssociatedJobStage(assoc, 'Joined');
      expect(validJoin, true);
      expect(assoc.stage, 'Joined');
      expect(assoc.official, 'JOINED');

      // 5. Dropped captures mandatory reason into internal comments
      final d2 = state.doctors.firstWhere((d) => d.id == 'd2');
      final j3 = state.jobs.firstWhere((j) => j.id == 'j3');
      final assoc2 =
          state.associatedFor(d2.id).firstWhere((a) => a.jobId == j3.id);

      state.updateAssociatedJobStage(assoc2, 'Dropped',
          dropReason: 'Candidate accepted another offer');
      expect(assoc2.stage, 'Dropped');
      expect(assoc2.official, 'DROPPED');
      expect(assoc2.dropReason, 'Candidate accepted another offer');
      expect(
          assoc2.comments
              .any((c) => c.contains('Candidate accepted another offer')),
          true);

      // 6. Never create duplicate Associated Job records
      final initialAssocCount = state.associatedJobs.length;
      final duplicateApply = state.simulateApply(doc, job, true);
      expect(duplicateApply, false,
          reason:
              'Cannot create duplicate application for already applied job');
      expect(state.associatedJobs.length, initialAssocCount);

      // 7. Schedule Callback
      final callbackTime = DateTime.now().add(const Duration(days: 2));
      final callbackScheduled = state.scheduleCallback(
        doctor: doc,
        job: job,
        callbackTime: callbackTime,
        desk: 'Hospital Desk',
        note: 'Discuss contract finalization',
      );
      expect(callbackScheduled, true);
      final callbackTask = state.tasks
          .firstWhere((t) => t.text.contains('Discuss contract finalization'));
      expect(callbackTask.assignedTo, job.hr);
      expect(callbackTask.followup, true);
    });

    test(
        'End-to-End Workflow Integration: Search -> Doctor Workspace -> Review Jobs -> Call -> Save -> Associated Job',
        () {
      // 1. Search doctor
      state.setSearchQuery('Meera');
      expect(state.filteredDoctors.length, 1);
      final doc = state.filteredDoctors.first;
      expect(doc.name, 'Dr. Meera Thomas');
      state.clearAllFilters();

      // 2. Doctor Workspace
      state.selectDoctor(doc);
      expect(state.selectedDoctor, doc);
      expect(state.isInCall, false);

      // 3. Review jobs
      state.setWorkspaceTab('Jobs');
      final recommendedJobs = state.filteredJobsFor(doc);
      expect(recommendedJobs.isNotEmpty, true);
      final eliteJob = recommendedJobs.firstWhere((j) => j.elite);

      // 4. Select Job / Associated Job to review
      state.selectJob(eliteJob);
      expect(state.selectedJob, eliteJob);

      // 5. Initiate call from context
      state.startCall();
      expect(state.isInCall, true);

      // 6. Rule: A normal phone call alone must NOT create a Candidate or Associated Job
      final initialCandidateFlag = doc.candidate;
      final initialAssocCount = state.associatedJobs.length;
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      state.saveCall(
        doc,
        'Call back later',
        'Spoke with Dr. Meera regarding Little Leaf Hospital paediatric role.',
        {0, 1, 2, 3},
        tomorrow,
      );

      expect(state.isInCall, false);
      expect(doc.candidate, initialCandidateFlag,
          reason: 'A normal phone call alone must not create a Candidate');
      expect(state.associatedJobs.length, initialAssocCount,
          reason:
              'A normal phone call alone must not create an Associated Job');

      // 7. Verify Follow-up task & Call record integration
      final followUpTask = state.tasks
          .firstWhere((t) => t.doctorId == doc.id && t.followup && !t.done);
      expect(followUpTask.text.contains(doc.name), true);
      final savedCall = state.calls.firstWhere((c) => c.doctorId == doc.id);
      expect(savedCall.outcome, 'Call back later');
      expect(savedCall.checkedPoints, 4);

      // 8. Rule: Request Details only for Elite jobs & requires ActForDoctors permission + consent
      state.setActForDoctorsPermission(false);
      final nonPermittedDetails =
          state.simulateRequestDetails(doc, eliteJob, true);
      expect(nonPermittedDetails, false,
          reason: 'Act For Doctors permission required');

      state.setActForDoctorsPermission(true);

      final nonEliteJob = state.jobs.firstWhere((j) => !j.elite);
      final invalidEliteReq =
          state.simulateRequestDetails(doc, nonEliteJob, true);
      expect(invalidEliteReq, false,
          reason: 'Request more details is only for eligible Elite jobs');

      final noConsentReq = state.simulateRequestDetails(doc, eliteJob, false);
      expect(noConsentReq, false,
          reason: 'Doctor agreement required for request details');

      // 9. Rule: Apply on behalf requires permission and doctor agreement
      state.setActForDoctorsPermission(false);
      expect(state.simulateApply(doc, eliteJob, true), false,
          reason: 'Act For Doctors permission required for apply');
      state.setActForDoctorsPermission(true);

      expect(state.simulateApply(doc, eliteJob, false), false,
          reason: 'Doctor agreement required for apply');

      // Dr. Meera has j4 associated in seed data (a4: Interested).
      // Applying officially transitions a4 to Applied with official NEW
      final applySuccess = state.simulateApply(doc, eliteJob, true);
      expect(applySuccess, true);
      final meeraAssoc =
          state.associatedFor(doc.id).firstWhere((a) => a.jobId == eliteJob.id);
      expect(meeraAssoc.stage, 'Applied');
      expect(meeraAssoc.official, 'NEW');

      // 10. Rule: The same Associated Job must open from both doctor and hospital workflows
      // Doctor workflow:
      state.selectJob(eliteJob);
      expect(state.selectedDoctor, doc);
      expect(state.selectedJob, eliteJob);

      // Hospital workflow:
      state.selectDoctor(null);
      state.selectJob(null);
      expect(state.selectedDoctor, isNull);
      expect(state.selectedJob, isNull);

      state.selectAssociatedJob(meeraAssoc);
      expect(state.selectedDoctor?.id, doc.id);
      expect(state.selectedJob?.id, eliteJob.id);
    });

    test(
        'Doctor vs Candidate Rules: Non-job actions preserve candidate=false, job actions set candidate=true',
        () {
      // 1. General Doctor creation defaults to candidate = false
      state.addDoctor(
        name: 'Dr. Kavya Nair',
        specialty: 'Cardiology',
        place: 'Thrissur, Kerala',
        experience: '5 years',
      );
      final newDoc = state.doctors.first;
      expect(newDoc.candidate, false);

      // Also verify existing non-candidate seed doctor (d4)
      final arjun = state.doctors.firstWhere((d) => d.id == 'd4');
      expect(arjun.candidate, false);

      // 2. Searching, filtering, and viewing must not turn Doctor into Candidate
      state.setSearchQuery('Kavya');
      state.setSpecialty('Cardiology');
      state.selectDoctor(newDoc);
      expect(newDoc.candidate, false);
      state.clearAllFilters();

      // 3. Logging a call and scheduling a follow-up must not create a Candidate
      final futureFollowUp = DateTime.now().add(const Duration(days: 1));
      state.saveCall(
        newDoc,
        'Call back later',
        'Initial intro call; discussed location preferences.',
        {0, 1},
        futureFollowUp,
      );
      expect(newDoc.candidate, false,
          reason: 'Calling and scheduling follow-up must not create Candidate');
      expect(state.associatedFor(newDoc.id).isEmpty, true);

      // 4. Creating a general follow-up task or callback must not create a Candidate
      state.createTask(newDoc.id, 'Send clinic schedule', futureFollowUp);
      final targetJob = state.jobs.firstWhere((j) => j.id == 'j3');
      state.scheduleCallback(
        doctor: newDoc,
        job: targetJob,
        callbackTime: futureFollowUp,
        desk: 'Doctor Desk',
      );
      expect(newDoc.candidate, false,
          reason: 'Creating follow-up tasks must not create Candidate');

      // 5. Qualifying job actions (Request Details / Apply on Behalf) create Candidate
      final eliteCardiologyJob =
          state.jobs.firstWhere((j) => j.id == 'j3'); // elite: true
      final requested =
          state.simulateRequestDetails(newDoc, eliteCardiologyJob, true);
      expect(requested, true);
      expect(newDoc.candidate, true,
          reason: 'Requesting details on a specific job creates Candidate');
      expect(state.associatedFor(newDoc.id).length, 1);

      // 6. Applying on behalf for another non-candidate doctor (d4) sets candidate = true
      final anyOpenJob = state.jobs.firstWhere((j) => j.id == 'j5');
      final applied = state.simulateApply(arjun, anyOpenJob, true);
      expect(applied, true);
      expect(arjun.candidate, true,
          reason: 'Applying on behalf creates Candidate relationship');
    });
  });
}
