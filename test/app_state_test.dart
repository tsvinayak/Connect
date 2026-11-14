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
      expect(newDoc.candidate, true);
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
  });
}
