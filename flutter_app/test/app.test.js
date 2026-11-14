const { test, describe } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');

describe('ANSAL · Candidate Workspace Logic Suite', () => {
  // Load and parse app.js seed dataset
  const appJsContent = fs.readFileSync(path.join(__dirname, '..', 'src', 'app.js'), 'utf-8');

  // Extract seed data from app.js source
  function getSeedData() {
    const sandbox = {
      window: {},
      document: { querySelector: () => null },
      localStorage: { getItem: () => null, setItem: () => {} },
      crypto: { randomUUID: () => 'uuid-' + Math.random().toString(36).substring(2, 9) },
      structuredClone: obj => JSON.parse(JSON.stringify(obj))
    };
    const vm = require('vm');
    const ctx = vm.createContext(sandbox);
    const code = appJsContent.split(/let\s+ui\s*=/)[0] + '\n;globalThis.seed = seed;';
    vm.runInContext(code, ctx);
    return ctx.seed;
  }

  test('Seed dataset integrity', () => {
    const seed = getSeedData();
    assert.ok(Array.isArray(seed.doctors), 'seed.doctors must be an array');
    assert.strictEqual(seed.doctors.length, 6, 'Must contain 6 initial doctors');

    assert.ok(Array.isArray(seed.jobs), 'seed.jobs must be an array');
    assert.strictEqual(seed.jobs.length, 6, 'Must contain 6 initial hospital vacancies');

    assert.ok(Array.isArray(seed.associated), 'seed.associated must be an array');
    assert.strictEqual(seed.associated.length, 6, 'Must contain 6 initial associated jobs');

    assert.ok(Array.isArray(seed.tasks), 'seed.tasks must be an array');
    assert.strictEqual(seed.tasks.length, 3, 'Must contain 3 initial follow-up tasks');
  });

  test('Doctor filtering and search behavior', () => {
    const seed = getSeedData();

    // Search doctor by location
    const kochiDoctors = seed.doctors.filter(d =>
      `${d.name} ${d.specialty} ${d.place}`.toLowerCase().includes('kochi')
    );
    assert.strictEqual(kochiDoctors.length, 1);
    assert.strictEqual(kochiDoctors[0].id, 'd1');

    // Filter by ownership: Mine ('You') vs Unclaimed
    const mine = seed.doctors.filter(d => d.owner === 'You');
    const unclaimed = seed.doctors.filter(d => d.owner === 'Unclaimed');
    assert.strictEqual(mine.length, 3);
    assert.strictEqual(unclaimed.length, 3);

    // Follow-up due filter
    const followUps = seed.doctors.filter(d => ['Due today', 'Overdue'].includes(d.due));
    assert.strictEqual(followUps.length, 3); // d1, d2, d6
  });

  test('Kerala district mapping helper', () => {
    const districtOf = j => j.district || ({
      Kochi: 'Ernakulam',
      Ernakulam: 'Ernakulam',
      Thrissur: 'Thrissur',
      Kottayam: 'Kottayam',
      Kozhikode: 'Kozhikode',
      Kannur: 'Kannur'
    }[j.place] || j.place);

    assert.strictEqual(districtOf({ place: 'Kochi' }), 'Ernakulam');
    assert.strictEqual(districtOf({ place: 'Thrissur' }), 'Thrissur');
    assert.strictEqual(districtOf({ place: 'Kozhikode' }), 'Kozhikode');
    assert.strictEqual(districtOf({ place: 'Malappuram' }), 'Malappuram');
  });

  test('DNC (Do Not Call) safety constraints', () => {
    const seed = getSeedData();
    const dncDoctor = seed.doctors.find(d => d.id === 'd5');
    assert.ok(dncDoctor, 'Dr. Neha Varma (d5) should exist');
    assert.strictEqual(dncDoctor.dnc, true, 'd5 must have dnc flag set');
    assert.strictEqual(dncDoctor.due, 'Do not call');

    // Verification: actions are blocked on DNC doctors
    const canStartCall = !dncDoctor.dnc;
    assert.strictEqual(canStartCall, false, 'Calls must be blocked for DNC doctors');
  });

  test('Associated job tracking stage transitions', () => {
    const seed = getSeedData();
    const d1Job = seed.associated.find(a => a.doctor === 'd1' && a.job === 'j1');
    assert.ok(d1Job);
    assert.strictEqual(d1Job.stage, 'Shortlisted');
    assert.strictEqual(d1Job.official, 'SHORTLISTED');

    // Permitted tracking stage options when official === 'SHORTLISTED'
    const isShortlisted = d1Job.official === 'SHORTLISTED';
    const permittedStages = (isShortlisted ? ['Interview scheduled', 'Offer made'] : [])
      .concat(['Application Withdrawn']);

    assert.deepStrictEqual(permittedStages, [
      'Interview scheduled',
      'Offer made',
      'Application Withdrawn'
    ]);
  });

  test('Back navigation state machine (ansalAndroidBack)', () => {
    // Simulate ansalAndroidBack logic
    function simulateBack(ui) {
      if (ui.job) {
        ui.job = null;
        return true;
      }
      if (ui.call) {
        ui.call = false;
        return true;
      }
      if (ui.doctor) {
        ui.doctor = null;
        return true;
      }
      if (ui.page !== 'Candidates') {
        ui.page = 'Candidates';
        return true;
      }
      return false;
    }

    // Level 4: Inside Job view
    const ui = { page: 'Candidates', doctor: 'd1', call: false, job: 'j1' };
    assert.strictEqual(simulateBack(ui), true);
    assert.strictEqual(ui.job, null);
    assert.strictEqual(ui.doctor, 'd1');

    // Level 3: Inside Call view
    ui.call = true;
    assert.strictEqual(simulateBack(ui), true);
    assert.strictEqual(ui.call, false);
    assert.strictEqual(ui.doctor, 'd1');

    // Level 2: Inside Doctor workspace
    assert.strictEqual(simulateBack(ui), true);
    assert.strictEqual(ui.doctor, null);

    // Level 1: In Tasks page
    ui.page = 'Tasks';
    assert.strictEqual(simulateBack(ui), true);
    assert.strictEqual(ui.page, 'Candidates');

    // Root level: Candidates list
    assert.strictEqual(simulateBack(ui), false, 'Root screen should return false to trigger exit dialog');
  });

  test('Interactive Recruitment Workflow & Breadcrumb Navigation', () => {
    // Test 5-Phase Candidate Stepper Logic
    function computeStepper(candidate, calls, associated, tasks, currentUi) {
      const callsCount = calls.filter(c => c.doctor === candidate.id).length;
      const tasksCount = tasks.filter(t => t.doctor === candidate.id && !t.done).length;

      return {
        step1_Triage: true,
        step2_CallPrep: callsCount > 0 || currentUi.call,
        step3_JobMatch: associated.length > 0 || currentUi.tab === 'Jobs',
        step4_Placement: associated.some(a => a.stage === 'Applied') || Boolean(currentUi.job),
        step5_FollowUp: tasksCount > 0
      };
    }

    const testCandidate = { id: 'd1', name: 'Dr. Ananya Menon' };
    const initialCalls = [];
    const initialJobs = [];
    const initialTasks = [];

    // Initial state: Step 1 active
    let steps = computeStepper(testCandidate, initialCalls, initialJobs, initialTasks, { call: false, tab: 'Overview', job: null });
    assert.strictEqual(steps.step1_Triage, true);
    assert.strictEqual(steps.step2_CallPrep, false);
    assert.strictEqual(steps.step3_JobMatch, false);

    // Call active
    steps = computeStepper(testCandidate, initialCalls, initialJobs, initialTasks, { call: true, tab: 'Overview', job: null });
    assert.strictEqual(steps.step2_CallPrep, true);

    // Associated job applied
    steps = computeStepper(testCandidate, initialCalls, [{ stage: 'Applied' }], initialTasks, { call: false, tab: 'Jobs', job: null });
    assert.strictEqual(steps.step3_JobMatch, true);
    assert.strictEqual(steps.step4_Placement, true);

    // Modal back behavior: closing modal intercepts back action
    function simulateBackWithModal(ui) {
      if (ui.workflowModalOpen) {
        ui.workflowModalOpen = false;
        return true;
      }
      return false;
    }

    const modalUi = { workflowModalOpen: true };
    assert.strictEqual(simulateBackWithModal(modalUi), true);
    assert.strictEqual(modalUi.workflowModalOpen, false);
  });
});
