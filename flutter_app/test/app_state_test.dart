import 'package:flutter_test/flutter_test.dart';
import 'package:zerotonin_candidate/state/app_state.dart';
import 'package:zerotonin_candidate/data/seed_data.dart';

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

    test('Doctor Filters Work Correctly', () {
      state.setOwnershipFilter('Mine');
      expect(state.filteredDoctors.every((d) => d.owner == 'You'), true);

      state.setOwnershipFilter('Unclaimed');
      expect(state.filteredDoctors.every((d) => d.owner == 'Unclaimed'), true);

      state.setOwnershipFilter('Follow-up due');
      expect(state.filteredDoctors.length, 3);

      state.setOwnershipFilter('All doctors');
      state.setSearchQuery('Kochi');
      expect(state.filteredDoctors.length, 1);
      expect(state.filteredDoctors.first.id, 'd1');
    });

    test('Kerala District Matching', () {
      final doc = state.doctors.firstWhere((d) => d.id == 'd1'); // General Medicine
      final recommendedJobs = state.filteredJobsFor(doc);
      expect(recommendedJobs.every((j) => j.specialty == 'General Medicine'), true);

      state.toggleDistrict('Ernakulam');
      final ernakulamJobs = state.filteredJobsFor(doc);
      expect(ernakulamJobs.every((j) => j.effectiveDistrict == 'Ernakulam'), true);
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

      state.saveCall(doc, 'Call back later', 'Doctor requested follow-up', {0, 1, 2}, tomorrow);

      expect(state.calls.length, 1);
      expect(doc.owner, 'You', reason: 'Calling unclaimed doctor claims ownership');
      expect(doc.due, 'Upcoming');

      // Verify task creation
      final task = state.tasks.firstWhere((t) => t.doctorId == doc.id && t.followup);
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
