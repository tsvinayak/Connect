/**
 * ANSAL · Candidate & Medical Recruiter Workspace
 * Modern Screen Navigation & Recruitment Workflow Architecture
 * Version: 0.3.4-demo
 */

// ============================================================================
// 1. DATA SEED & ENTITY DEFINITIONS
// ============================================================================
const seed = {
  doctors: [
    {
      id: 'd1',
      name: 'Dr. Ananya Menon',
      specialty: 'General Medicine',
      place: 'Kochi, Kerala',
      initials: 'AM',
      owner: 'You',
      plus: true,
      verified: true,
      next: 'Discuss shortlist with Lakeside Hospital',
      due: 'Due today',
      intent: 'Actively looking',
      experience: '6 years',
      preference: 'Kochi, Thrissur',
      candidate: true
    },
    {
      id: 'd2',
      name: 'Dr. Rahul Nair',
      specialty: 'Cardiology',
      place: 'Thrissur, Kerala',
      initials: 'RN',
      owner: 'Unclaimed',
      verified: true,
      next: 'Follow up on application progress',
      due: 'Overdue',
      intent: 'Passively looking',
      experience: '8 years',
      preference: 'Thrissur, Kochi',
      candidate: true
    },
    {
      id: 'd3',
      name: 'Dr. Meera Thomas',
      specialty: 'Paediatrics',
      place: 'Kottayam, Kerala',
      initials: 'MT',
      owner: 'You',
      verified: true,
      next: 'Share suitable paediatric vacancies',
      due: 'Tomorrow',
      intent: 'Actively looking',
      experience: '4 years',
      preference: 'Kottayam',
      candidate: true
    },
    {
      id: 'd4',
      name: 'Dr. Arjun Pillai',
      specialty: 'Anaesthesiology',
      place: 'Kozhikode, Kerala',
      initials: 'AP',
      owner: 'Unclaimed',
      plus: true,
      next: 'First conversation · understand preferences',
      due: 'Never called',
      intent: 'Exploring opportunities',
      experience: '5 years',
      preference: 'Kozhikode, Kannur',
      candidate: false
    },
    {
      id: 'd5',
      name: 'Dr. Neha Varma',
      specialty: 'General Medicine',
      place: 'Ernakulam, Kerala',
      initials: 'NV',
      owner: 'You',
      verified: true,
      next: 'Doctor requested no further contact',
      due: 'Do not call',
      dnc: true,
      intent: 'Not looking',
      experience: '7 years',
      preference: 'Ernakulam',
      candidate: true
    },
    {
      id: 'd6',
      name: 'Dr. Joseph Mathew',
      specialty: 'Radiology',
      place: 'Kannur, Kerala',
      initials: 'JM',
      owner: 'Unclaimed',
      verified: true,
      next: 'Check availability for hospital interview',
      due: 'Due today',
      intent: 'Actively looking',
      experience: '10 years',
      preference: 'Kannur, Kozhikode',
      candidate: true
    }
  ],
  jobs: [
    {
      id: 'j1',
      title: 'Consultant Physician',
      hospital: 'Lakeside Multispecialty Hospital',
      place: 'Kochi',
      specialty: 'General Medicine',
      salary: '₹1.5L – ₹2L / month',
      elite: true,
      open: true,
      score: 96,
      description: 'Full-time consultant role in a multidisciplinary medicine team. Six-day schedule, with duty arrangements discussed at interview.',
      hr: 'Priya · HR Manager'
    },
    {
      id: 'j2',
      title: 'Senior Consultant — General Medicine',
      hospital: 'Green Valley Medical Centre',
      place: 'Thrissur',
      specialty: 'General Medicine',
      salary: '₹1.8L – ₹2.4L / month',
      elite: false,
      open: true,
      score: 89,
      description: 'Lead outpatient and inpatient general medicine services. Accommodation support available; final terms confirmed by the hospital.',
      hr: 'Arun · Recruitment'
    },
    {
      id: 'j3',
      title: 'Consultant Cardiologist',
      hospital: 'Northshore Heart Institute',
      place: 'Thrissur',
      specialty: 'Cardiology',
      salary: '₹2.5L – ₹3.5L / month',
      elite: true,
      open: true,
      score: 94,
      description: 'Cardiology consultant position with inpatient and outpatient responsibilities. Discuss procedural scope directly with the hospital.',
      hr: 'Devika · HR Lead'
    },
    {
      id: 'j4',
      title: 'Consultant Paediatrician',
      hospital: 'Little Leaf Hospital',
      place: 'Kottayam',
      specialty: 'Paediatrics',
      salary: '₹1.3L – ₹1.8L / month',
      elite: true,
      open: true,
      score: 97,
      description: 'Join the paediatrics team for outpatient clinics and inpatient care. On-call schedule to be agreed with the hospital.',
      hr: 'Susan · HR Manager'
    },
    {
      id: 'j5',
      title: 'Consultant Anaesthesiologist',
      hospital: 'Westwood Medical Centre',
      place: 'Kozhikode',
      specialty: 'Anaesthesiology',
      salary: '₹1.6L – ₹2.2L / month',
      elite: true,
      open: true,
      score: 93,
      description: 'Full-time anaesthesia position. The hospital will confirm theatre schedules, on-call duties and final terms.',
      hr: 'Kiran · HR Manager'
    },
    {
      id: 'j6',
      title: 'Consultant Radiologist',
      hospital: 'Harbour Diagnostics',
      place: 'Kannur',
      specialty: 'Radiology',
      salary: 'Negotiable',
      elite: false,
      open: true,
      score: 95,
      description: 'Consultant radiology position. Review the reporting scope and interview arrangements with the hospital.',
      hr: 'Reena · HR Lead'
    }
  ],
  associated: [
    { id: 'a1', doctor: 'd1', job: 'j1', stage: 'Shortlisted', official: 'SHORTLISTED', comments: [] },
    { id: 'a2', doctor: 'd1', job: 'j2', stage: 'Applied', official: 'NEW', comments: [] },
    { id: 'a3', doctor: 'd2', job: 'j3', stage: 'Applied', official: 'NEW', comments: [] },
    { id: 'a4', doctor: 'd3', job: 'j4', stage: 'Interested', official: null, comments: [] },
    { id: 'a5', doctor: 'd5', job: 'j2', stage: 'Applied', official: 'NEW', comments: [] },
    { id: 'a6', doctor: 'd6', job: 'j6', stage: 'Shortlisted', official: 'SHORTLISTED', comments: [] }
  ],
  calls: [],
  notes: [
    {
      doctor: 'd1',
      text: 'Currently in Kochi. Interested in a consultant role with predictable working hours. Asked us to check application progress.',
      date: 'Previous conversation'
    }
  ],
  tasks: [
    { id: 't1', doctor: 'd1', text: 'Discuss shortlist with Lakeside Hospital', due: 'Today', done: false },
    { id: 't2', doctor: 'd2', text: 'Follow up on application progress', due: 'Overdue', done: false },
    { id: 't3', doctor: 'd3', text: 'Share suitable paediatric vacancies', due: 'Tomorrow', done: false }
  ],
  outreach: [],
  drafts: {}
};

// ============================================================================
// 2. PERSISTENCE LAYER & REACTIVE STATE
// ============================================================================
let db;
try {
  db = JSON.parse(localStorage.getItem('ansal-demo-v2')) || structuredClone(seed);
} catch {
  db = structuredClone(seed);
}

function persist() {
  localStorage.setItem('ansal-demo-v2', JSON.stringify(db));
}

let ui = {
  page: 'Candidates',       // 'Candidates' | 'Tasks' | 'Calls' | 'Workflow'
  doctor: null,             // Selected doctor id (e.g. 'd1')
  tab: 'Overview',          // 'Overview' | 'Jobs' | 'Applications' | 'History'
  filter: 'All doctors',    // 'All doctors' | 'Mine' | 'Unclaimed' | 'Follow-up due' | 'Never called'
  search: '',
  filters: false,
  specialty: 'All specialties',
  onlyCandidates: false,
  job: null,                // Selected job id (e.g. 'j1')
  call: false,              // In Call Workspace mode
  calltab: 'Call notes',    // 'Call notes' | 'Jobs' | 'Applications' | 'History'
  jobMode: 'Recommended',   // 'Recommended' | 'Search all jobs'
  jobSearch: '',
  permissions: false,
  locationOpen: false,
  locationState: 'Kerala',
  districts: [],
  workflowModalOpen: false, // Step-by-step interactive workflow drawer/modal
  newTask: false
};

let toastTimer;
const $ = s => document.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

function toast(s) {
  const el = $('#toast');
  if (!el) return;
  el.textContent = s;
  el.style.display = 'block';
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => { el.style.display = 'none'; }, 4500);
}

const doctor = () => db.doctors.find(d => d.id === ui.doctor);
const associated = d => (d ? db.associated.filter(a => a.doctor === d.id) : []);
const job = id => db.jobs.find(j => j.id === id);

// ============================================================================
// 3. ICONS & UI ATOMS
// ============================================================================
const icons = {
  people: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M22 21v-2a4 4 0 0 0-3-3.87"/><circle cx="9" cy="7" r="4"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
  calendar: '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 11h18M8 15h2M14 15h2M8 18h2"/>',
  job: '<rect x="3" y="7" width="18" height="14" rx="2"/><path d="M8 7V4h8v3M3 12a24 24 0 0 0 18 0M10 12h4"/>',
  pin: '<path d="M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="3"/>',
  search: '<circle cx="10.5" cy="10.5" r="7.5"/><path d="m16 16 5 5"/>',
  filters: '<path d="M3 6h7M14 6h7M3 12h2M9 12h12M3 18h12M19 18h2"/><circle cx="12" cy="6" r="2"/><circle cx="7" cy="12" r="2"/><circle cx="17" cy="18" r="2"/>',
  phone: '<path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .3 1.9.7 2.7a2 2 0 0 1-.5 2.1L8 9.8a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.5c.8.4 1.7.6 2.7.7a2 2 0 0 1 1.9 2.2Z"/>',
  chevron: '<path d="m9 5 7 7-7 7"/>',
  task: '<rect x="4" y="5" width="16" height="17" rx="2"/><path d="M8 2v5M16 2v5M4 10h16m-12 6 3 3 5-6"/>',
  workflow: '<circle cx="6" cy="6" r="3"/><circle cx="6" cy="18" r="3"/><circle cx="18" cy="12" r="3"/><path d="m8.5 7.5 7 3.5m-7 5.5 7-3.5"/>',
  close: '<path d="M18 6 6 18M6 6l12 12"/>',
  check: '<path d="M20 6 9 17l-5-5"/>'
};

function icon(name) {
  return `<svg class="ui-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${icons[name] || icons.job}</svg>`;
}

// Kerala district helpers
const keralaDistricts = [
  'Alappuzha', 'Ernakulam', 'Idukki', 'Kannur', 'Kasaragod',
  'Kollam', 'Kottayam', 'Kozhikode', 'Malappuram', 'Palakkad',
  'Pathanamthitta', 'Thiruvananthapuram', 'Thrissur', 'Wayanad'
];

const districtOf = j => j.district || ({
  Kochi: 'Ernakulam',
  Ernakulam: 'Ernakulam',
  Thrissur: 'Thrissur',
  Kottayam: 'Kottayam',
  Kozhikode: 'Kozhikode',
  Kannur: 'Kannur'
}[j.place] || j.place);

const jobPool = d => db.jobs.filter(j =>
  (ui.jobMode === 'Search all jobs' || j.specialty === d.specialty) &&
  `${j.title} ${j.hospital} ${j.place} ${j.id}`.toLowerCase().includes(ui.jobSearch.toLowerCase())
);

// ============================================================================
// 4. SCREEN NAVIGATION & ROUTER HELPERS
// ============================================================================
const points = [
  'Is this a convenient time to speak?',
  'Confirm current role and availability',
  'Discuss preferred location and work schedule',
  'Review relevant vacancies and applications',
  'Agree on the next step and follow-up'
];

function draft(d) {
  return db.drafts[d.id] || (db.drafts[d.id] = { text: '', outcome: '', follow: '', checks: [] });
}

// Navigation Bar
function nav() {
  const pageTitle = ui.page === 'Candidates'
    ? '<span>Hello,</span><br><strong>Ansal</strong>'
    : ui.page === 'Tasks'
      ? 'Tasks'
      : ui.page === 'Workflow'
        ? 'Workflow Architecture'
        : 'Calls';

  return `
    <header class="${ui.page === 'Candidates' ? 'candidates-header' : ''}">
      <div class="section-header">${pageTitle}</div>
      <nav class="topnav">
        ${['Candidates', 'Tasks', 'Calls', 'Workflow'].map((n, i) => `
          <button data-nav="${n}" class="${ui.page === n ? 'active' : ''}">
            ${icon(['people', 'task', 'phone', 'workflow'][i])}${n}
          </button>
        `).join('')}
      </nav>
      <div class="header-right">
        <button class="workflow-btn" data-action="toggle-workflow" aria-label="Open recruitment workflow guide">
          ${icon('workflow')}<span>Workflow Guide</span>
        </button>
        <button class="avatar" data-action="account" aria-label="Anjali K. · Demo account">AK</button>
      </div>
    </header>
  `;
}

// Mobile Bottom Navigation
function bottom() {
  return `
    <nav class="bottomnav" aria-label="Main navigation">
      ${['Candidates', 'Tasks', 'Calls', 'Workflow'].map((n, i) => `
        <button data-nav="${n}" class="${ui.page === n ? 'active' : ''}" ${ui.page === n ? 'aria-current="page"' : ''}>
          ${icon(['people', 'task', 'phone', 'workflow'][i])}<span>${n}</span>
        </button>
      `).join('')}
    </nav>
  `;
}

// Dynamic Breadcrumb Trail
function breadcrumbs() {
  const d = doctor();
  const j = ui.job ? job(ui.job) : null;
  const parts = [];

  parts.push(`<button data-nav="Candidates">Candidates</button>`);

  if (d) {
    if (ui.job && j) {
      parts.push(`<button data-action="closejob">${esc(d.name)}</button>`);
      parts.push(`<span>${esc(j.title)}</span>`);
    } else if (ui.call) {
      parts.push(`<button data-action="leavecall">${esc(d.name)}</button>`);
      parts.push(`<span>Call Workspace</span>`);
    } else {
      parts.push(`<span>${esc(d.name)}</span>`);
    }
  }

  return `
    <nav class="breadcrumbs" aria-label="Breadcrumb navigation">
      ${parts.join('<span class="crumb-sep">/</span>')}
    </nav>
  `;
}

// Candidate Workflow Progress Stepper (Visible on candidate screens)
function candidateStepper(d) {
  if (!d) return '';
  const as = associated(d);
  const callsCount = db.calls.filter(c => c.doctor === d.id).length;
  const tasksCount = db.tasks.filter(t => t.doctor === d.id && !t.done).length;

  const step1 = true;                                // Triage
  const step2 = callsCount > 0 || ui.call;           // Call Prep / Outreach
  const step3 = as.length > 0 || ui.tab === 'Jobs';  // Vacancy Discovery
  const step4 = as.some(a => a.stage === 'Applied'); // Application
  const step5 = tasksCount > 0;                      // Follow-up scheduled

  return `
    <div class="candidate-stepper" aria-label="Candidate recruitment progress">
      <div class="stepper-item ${step1 ? 'done' : 'current'}">
        <span class="stepper-dot">1</span>
        <span>1. Triage</span>
      </div>
      <span class="stepper-arrow">→</span>
      <div class="stepper-item ${step2 ? 'done' : ui.call ? 'current' : ''}">
        <span class="stepper-dot">2</span>
        <span>2. Call Prep</span>
      </div>
      <span class="stepper-arrow">→</span>
      <div class="stepper-item ${step3 ? 'done' : ui.tab === 'Jobs' ? 'current' : ''}">
        <span class="stepper-dot">3</span>
        <span>3. Job Match</span>
      </div>
      <span class="stepper-arrow">→</span>
      <div class="stepper-item ${step4 ? 'done' : ui.job ? 'current' : ''}">
        <span class="stepper-dot">4</span>
        <span>4. Placement</span>
      </div>
      <span class="stepper-arrow">→</span>
      <div class="stepper-item ${step5 ? 'done' : ''}">
        <span class="stepper-dot">5</span>
        <span>5. Follow-up</span>
      </div>
    </div>
  `;
}

// ============================================================================
// 5. SCREEN VIEWS
// ============================================================================

// --- SCREEN 1: CANDIDATES DIRECTORY ---
function list() {
  const rows = db.doctors.filter(d =>
    (!ui.onlyCandidates || d.candidate) &&
    (ui.specialty === 'All specialties' || d.specialty === ui.specialty) &&
    `${d.name} ${d.specialty} ${d.place}`.toLowerCase().includes(ui.search.toLowerCase()) &&
    (ui.filter === 'All doctors' ||
      (ui.filter === 'Mine' && d.owner === 'You') ||
      (ui.filter === 'Unclaimed' && d.owner === 'Unclaimed') ||
      (ui.filter === 'Follow-up due' && ['Due today', 'Overdue'].includes(d.due)) ||
      (ui.filter === 'Never called' && !db.calls.some(c => c.doctor === d.id)))
  );

  return `
    <div class="stats">
      ${[
        [db.doctors.filter(d => d.candidate).length, 'Candidates', 'people'],
        [db.tasks.filter(t => !t.done).length, 'Open follow-ups', 'calendar'],
        [db.associated.filter(a => !['Joined', 'Dropped', 'Application Withdrawn'].includes(a.stage)).length, 'Active associated jobs', 'job']
      ].map((x, i) => `
        <div class="stat stat-${i}" aria-label="${x[0]} ${x[1]}">
          <div class="symbol">${icon(x[2])}</div>
          <strong>${x[0]}</strong>
          <span class="stat-label">${x[1]}</span>
        </div>
      `).join('')}
    </div>

    <div class="toolbar">
      <div class="searchrow">
        <label class="search-shell">
          ${icon('search')}
          <input class="search" id="search" aria-label="Search doctors" placeholder="Search doctors by name, specialty or location" value="${esc(ui.search)}">
        </label>
        <button class="secondary filter-trigger" data-action="filters" aria-label="Filter doctors" aria-expanded="${ui.filters}">
          ${icon('filters')}<span>Filters</span>
        </button>
      </div>

      <div class="chips">
        ${[
          ['All doctors', 'All'],
          ['Mine', 'Mine'],
          ['Unclaimed', 'Unclaimed'],
          ['Follow-up due', 'Follow-up']
        ].map(([f, label]) => `
          <button class="chip ${ui.filter === f ? 'active' : ''}" data-filter="${f}">${label}</button>
        `).join('')}
      </div>

      ${ui.filters ? `
        <div class="filterbox">
          <select id="specialty" aria-label="Specialty">
            ${['All specialties', ...new Set(db.doctors.map(d => d.specialty))].map(x => `
              <option ${x === ui.specialty ? 'selected' : ''}>${x}</option>
            `).join('')}
          </select>
          <label class="check">
            <input id="candidateonly" type="checkbox" ${ui.onlyCandidates ? 'checked' : ''}>Candidates only
          </label>
          <button class="chip ${ui.filter === 'Never called' ? 'active' : ''}" data-filter="Never called">Never called</button>
        </div>
      ` : ''}
    </div>

    <div class="cards">
      ${rows.map(card).join('') || '<div class="empty">No doctors found.</div>'}
    </div>
  `;
}

function card(d) {
  const as = associated(d);
  return `
    <article class="doctor">
      <div class="person">
        <div class="initials">${d.initials}</div>
        <div class="person-text">
          <h3>${esc(d.name)}</h3>
          <p class="muted">${d.specialty}</p>
        </div>
        ${d.plus ? '<span class="tag gold">★ Plus</span>' : ''}
      </div>

      <div class="info">
        <span>${icon('pin')}${d.place.split(',')[0]}</span>
        <span>${icon('job')}${as.length} ${as.length === 1 ? 'job' : 'jobs'}</span>
        <span class="experience">${icon('job')}${d.experience}</span>
      </div>

      ${d.dnc ? '<span class="compact-status">Do not call</span>' : !d.candidate ? '<span class="compact-status neutral">Doctor</span>' : ''}
      <button class="open-doctor" data-doctor="${d.id}" aria-label="Open ${esc(d.name)} workspace">${icon('chevron')}</button>
    </article>
  `;
}

// --- SCREEN 2: DOCTOR WORKSPACE ---
function hero(d) {
  return `
    <button class="back" data-action="back">← ${ui.call ? 'Back to call' : ui.job ? 'Back to workspace' : 'All doctors'}</button>
    <div class="profilehero">
      <div class="person">
        <div class="initials">${d.initials}</div>
        <div>
          <div style="margin-bottom:7px">
            <span class="tag ${d.candidate ? '' : 'gray'}">${d.candidate ? 'CANDIDATE' : 'DOCTOR'}</span>
            ${d.dnc ? '<span class="tag red">DO NOT CALL</span>' : ''}
          </div>
          <h2>${d.name}</h2>
          <p class="muted">${d.specialty} · ${d.place}</p>
        </div>
      </div>
      <button class="primary" data-action="startcall" ${d.dnc ? 'disabled' : ''}>
        ${icon('phone')}<span>${ui.call ? 'Call workspace' : 'Prepare call'}</span>
      </button>
    </div>
  `;
}

function workspace(d) {
  return `
    ${breadcrumbs()}
    ${candidateStepper(d)}
    ${hero(d)}
    <div class="tabs">
      ${['Overview', 'Jobs', 'Applications', 'History'].map(t => `
        <button data-tab="${t}" class="${ui.tab === t ? 'active' : ''}">
          ${t}${t === 'Applications' ? ` (${associated(d).length})` : ''}
        </button>
      `).join('')}
    </div>
    <div>
      <section>
        ${ui.tab === 'Overview' ? overview(d) : ui.tab === 'Jobs' ? jobs(d) : ui.tab === 'Applications' ? applications(d) : history(d)}
      </section>
    </div>
  `;
}

function overview(d) {
  return `
    <div class="panel">
      <h3>Doctor at a glance</h3>
      <div class="muted">Current intent</div>
      <p style="margin:6px 0 20px"><span class="tag">${d.intent}</span></p>
      ${[
        ['Experience', d.experience],
        ['Preferred locations', d.preference],
        ['Owner', d.owner],
        ['Contact', 'Demo contact · no real number']
      ].map(x => `
        <div class="row">
          <span class="muted">${x[0]}</span>
          <span style="font-size:12px;text-align:right">${x[1]}</span>
        </div>
      `).join('')}
    </div>

    <div class="panel">
      <div class="cardtop">
        <h3>Associated jobs</h3>
        <button class="smalllink" data-tab="Applications">View all →</button>
      </div>
      ${applications(d, true)}
    </div>

    <div class="panel">
      <h3>Next steps</h3>
      ${taskrows(d.id)}
      <button class="smalllink" data-action="addtask">+ Add a task</button>
    </div>

    <h3 style="margin:24px 0 15px">Recommended for ${d.name.split(' ')[1]}</h3>
    ${jobs(d, true)}
  `;
}

function applications(d, compact = false) {
  const as = associated(d);
  if (!as.length) {
    return '<p class="muted">No applications or details requests yet. Opening a job creates no record.</p>';
  }
  return as.map(a => {
    const j = job(a.job);
    return `
      <button class="row" style="width:100%;text-align:left" data-job="${j.id}">
        <div>
          <h3>${j.title}</h3>
          <p class="muted">${j.hospital} · ${j.place}</p>
        </div>
        <span class="tag">${a.stage}</span>
      </button>
    `;
  }).join('');
}

function locationMenu(d) {
  const pool = jobPool(d);
  const count = x => pool.filter(j => districtOf(j) === x).length;

  return `
    <section id="job-location-menu" class="location-menu" aria-label="Job location filter">
      <div class="location-heading">
        <button data-location="toggle" aria-expanded="${ui.locationOpen}">
          ⌖ &nbsp; LOCATION <span class="location-summary">${ui.districts.length ? ui.districts.length + ' selected' : 'All districts'}</span>
        </button>
        <button class="location-clear" data-location="clear">Clear</button>
      </div>
      ${ui.locationOpen ? `
        <div class="selected-districts">
          ${ui.districts.map(x => `
            <button data-district="${x}" aria-label="Remove ${x}" class="selected-district">${x} <span>${count(x)}</span> ×</button>
          `).join('')}
        </div>
        <label class="location-state">STATE
          <select id="location-state" aria-label="Job state">
            <option value="Kerala" ${ui.locationState === 'Kerala' ? 'selected' : ''}>Kerala</option>
          </select>
        </label>
        <div class="district-options">
          <button data-location="all" class="district-chip ${!ui.districts.length ? 'selected' : ''}" aria-pressed="${!ui.districts.length}">
            All districts <span>${ui.districts.length}/${keralaDistricts.length}</span>
          </button>
          ${keralaDistricts.map(x => `
            <button data-district="${x}" class="district-chip ${ui.districts.includes(x) ? 'selected' : ''}" aria-pressed="${ui.districts.includes(x)}">
              ${x} <span>${count(x)}</span>
            </button>
          `).join('')}
        </div>
        <div class="location-footnote">Vacancy counts before location filtering · Demo data</div>
      ` : ''}
    </section>
  `;
}

function jobs(d, compact = false) {
  const js = jobPool(d).filter(j => !ui.districts.length || ui.districts.includes(districtOf(j)));

  return `
    ${!compact ? `
      <div class="chips" style="margin-bottom:16px">
        ${['Recommended', 'Search all jobs'].map(x => `
          <button data-jobmode="${x}" class="chip ${ui.jobMode === x ? 'active' : ''}">${x}</button>
        `).join('')}
        <button class="chip ${ui.locationOpen || ui.districts.length ? 'active' : ''}" data-location="toggle" aria-expanded="${ui.locationOpen}" aria-controls="job-location-menu">
          Location${ui.districts.length ? ' (' + ui.districts.length + ')' : ''}
        </button>
      </div>
      <input id="jobsearch" class="search" style="width:100%;margin-bottom:18px" placeholder="Search title, hospital, location or job code" aria-label="Search jobs" value="${esc(ui.jobSearch)}">
      ${ui.locationOpen ? locationMenu(d) : ''}
      <div class="location-results" role="status">
        ${js.length} ${js.length === 1 ? 'vacancy' : 'vacancies'}${ui.districts.length ? ' in selected districts' : ' across all districts'}
      </div>
    ` : ''}
    <div class="jobgrid">
      ${js.map(j => `
        <article class="job">
          <div class="cardtop">
            <span class="tag ${j.elite ? 'gold' : 'gray'}">${j.elite ? '✦ ELITE' : 'OPEN VACANCY'}</span>
            <span class="muted">${j.specialty === d.specialty ? j.score + '% match' : 'Explore'}</span>
          </div>
          <h3>${j.title}</h3>
          <p class="muted">${j.hospital}<br>⌖ ${j.place} · Full time</p>
          <div class="salary">${j.salary}</div>
          <button class="secondary" style="margin-top:16px;width:100%" data-job="${j.id}">View job details ↗</button>
        </article>
      `).join('') || '<p class="muted">No matching vacancies. Try Search all jobs.</p>'}
    </div>
  `;
}

function history(d) {
  return `
    <div class="panel">
      <h3>Already on file</h3>
      ${db.notes.filter(n => n.doctor === d.id).map(n => `
        <div class="note">
          <span class="muted">${esc(n.date)}</span>
          <p>${esc(n.text)}</p>
        </div>
      `).join('') || '<p class="muted">No conversations recorded yet.</p>'}
    </div>

    <div class="panel">
      <h3>Call history</h3>
      ${db.calls.filter(c => c.doctor === d.id).map(c => `
        <div class="row">
          <span>${esc(c.outcome)}</span>
          <span class="muted">${new Date(c.date).toLocaleString('en-IN', { timeZone: 'Asia/Kolkata' })} IST</span>
        </div>
      `).join('') || '<p class="muted">No saved calls.</p>'}
    </div>
  `;
}

// --- SCREEN 3: JOB DETAILS & PLACEMENT SCREEN ---
function jobView(d) {
  const j = job(ui.job);
  const a = associated(d).find(a => a.job === j.id);

  return `
    ${breadcrumbs()}
    <button class="back" data-action="closejob">← ${ui.call ? 'Back to call workspace' : 'Back to candidate workspace'}</button>
    ${ui.call ? '<div class="callbar">Call preparation in progress · Notes retained</div>' : ''}
    <div class="heading">
      <div>
        <div class="eyebrow">${j.id.toUpperCase()} · ${j.elite ? 'ELITE VACANCY' : 'VACANCY'}</div>
        <h1>${j.title}</h1>
        <p class="muted">${j.hospital} · ${j.place}</p>
      </div>
      <span class="tag">${j.open ? 'Open' : 'Closed'}</span>
    </div>

    <div class="workspace">
      <section>
        <div class="panel">
          <h3>About the opportunity</h3>
          <p class="muted">${j.description}</p>
          <div class="salary">${j.salary}</div>
          <div class="row"><span class="muted">Specialty</span>${j.specialty}</div>
          <div class="row"><span class="muted">Employment</span>Full time</div>
          <div class="row"><span class="muted">HR contact</span>${j.hr}</div>
          <p class="muted" style="margin-top:16px">All hospital and vacancy information is fictional.</p>
        </div>

        ${a ? `
          <div class="panel">
            <h3>Shared Associated Job · ${a.id.toUpperCase()}</h3>
            <div class="row">
              <span>Recruiter stage</span>
              <span class="tag">${a.stage}</span>
            </div>
            <div class="row">
              <span class="muted">Official application status</span>
              <span>${a.official || 'No application'}</span>
            </div>
            <p class="muted" style="margin-top:16px">Shortlist, Joined and hospital rejection need the existing status permission and application flow. Those controls are unavailable in this demo role.</p>
            <label class="field">Tracking stage
              <select id="stage" ${d.dnc ? 'disabled' : ''}>
                <option value="">Choose permitted tracking stage</option>
                ${(a.official === 'SHORTLISTED' && !['Joined', 'Dropped', 'Application Withdrawn'].includes(a.stage) ? ['Interview scheduled', 'Offer made'] : [])
                  .concat(!['Joined', 'Dropped', 'Application Withdrawn'].includes(a.stage) ? ['Application Withdrawn'] : [])
                  .map(s => `<option>${s}</option>`).join('')}
              </select>
            </label>

            <h3 style="margin-top:25px">Team comments</h3>
            ${a.comments.map(c => `<div class="note">${esc(c)}</div>`).join('')}
            <label class="field">Add an internal comment
              <textarea id="comment" ${d.dnc ? 'disabled' : ''} style="min-height:75px" placeholder="Update for your team"></textarea>
            </label>
            <button class="secondary" data-action="comment" ${d.dnc ? 'disabled' : ''}>Save comment</button>
          </div>
        ` : ''}
      </section>

      <aside>
        <div class="panel">
          <h3>For ${d.name}</h3>
          <p class="muted">${a ? 'This job is already associated with the doctor.' : 'Viewing this vacancy does not create a candidate or an Associated Job.'}</p>
          ${d.dnc ? '<p class="error">Do not call: all actions are blocked.</p>' : ''}
          <label class="check">
            <input id="consent" type="checkbox" ${d.dnc ? 'disabled' : ''}>The doctor agreed to this action.
          </label>
          <button class="primary" style="width:100%" data-action="apply" ${d.dnc || a?.official || !j.open ? 'disabled' : ''}>
            Simulate apply on behalf
          </button>
          <button class="secondary" style="width:100%;margin-top:10px" data-action="request" ${d.dnc || a || !j.elite || !j.open ? 'disabled' : ''}>
            Simulate request details
          </button>
          <p class="muted" style="margin-top:14px">
            ${a?.official ? 'Already applied.' : a ? 'Details already requested.' : !j.elite ? 'Details requests are for Elite jobs only.' : 'Consent is required before taking action.'} Demo actions send no notifications.
          </p>
        </div>
      </aside>
    </div>
  `;
}

// --- SCREEN 4: GUIDED CALL WORKSPACE ---
function callView(d) {
  const dr = draft(d);
  return `
    ${breadcrumbs()}
    <button class="back" data-action="leavecall">← Candidate workspace · draft retained</button>
    <div class="callbar">
      <div class="calltitle">
        <span style="font-size:25px">◌</span>
        <div>
          <small>CALL WORKSPACE · SIMULATION</small>
          <strong>${d.name}</strong>
        </div>
      </div>
      <span class="tag">${d.specialty}</span>
    </div>

    <div class="tabs">
      ${['Call notes', 'Jobs', 'Applications', 'History'].map(t => `
        <button data-calltab="${t}" class="${ui.calltab === t ? 'active' : ''}">${t}</button>
      `).join('')}
    </div>

    <div class="calllayout">
      <section>
        ${ui.calltab === 'Call notes' ? `
          <div class="panel">
            <h3>Talking points <span class="muted">${dr.checks.length} / ${points.length}</span></h3>
            ${points.map((p, i) => `
              <label class="check">
                <input type="checkbox" data-point="${i}" ${dr.checks.includes(i) ? 'checked' : ''}>${p}
              </label>
            `).join('')}
            <label class="field">Conversation notes
              <textarea id="callnotes" placeholder="Situation: Where is the doctor now?&#10;Wants: What are they looking for?&#10;Next step: What did you agree?">${esc(dr.text)}</textarea>
            </label>
            <p class="muted">Draft saved while you browse jobs and applications.</p>
          </div>
        ` : ui.calltab === 'Jobs' ? jobs(d) : ui.calltab === 'Applications' ? `
          <div class="panel">
            <h3>Associated jobs and applications</h3>
            ${applications(d)}
          </div>
        ` : history(d)}
      </section>

      <aside>
        <div class="panel">
          <h3>Record the conversation</h3>
          <p class="muted" style="margin-bottom:16px">Calls are made outside this prototype. No call is placed here.</p>
          <div class="outcomes">
            ${['Connected', 'Call back later', 'Not reachable', 'Wrong number', 'Not interested', 'Do not call'].map(o => `
              <button data-outcome="${o}" class="${dr.outcome === o ? 'active' : ''}">${o}</button>
            `).join('')}
          </div>
          <label class="field">Next follow-up · India time
            <input type="datetime-local" id="follow" value="${esc(dr.follow)}">
          </label>
          <p class="muted">Required for “Call back later”. Creates a linked task and outreach entry.</p>
          <p id="callerror" class="error" style="margin:12px 0"></p>
          <button class="primary" style="width:100%" data-action="savecall">Save simulated call</button>
        </div>

        <div class="panel">
          <h3>Candidate context</h3>
          <p class="muted">${d.specialty} · ${d.experience}<br>Prefers ${d.preference}</p>
          <button class="smalllink" style="margin-top:16px" data-calltab="Applications">Check applications →</button>
        </div>
      </aside>
    </div>
  `;
}

// --- SCREEN 5: TASKS SCREEN ---
function taskrows(id) {
  const ts = db.tasks.filter(t => (!id || t.doctor === id) && !t.done);
  if (!ts.length) {
    return '<p class="muted" style="margin:16px 0">All clear. No open tasks here.</p>';
  }
  return ts.map(t => `
    <div class="row">
      <button class="taskcheck" data-complete="${t.id}" aria-label="Complete ${esc(t.text)}"></button>
      <button style="flex:1;text-align:left" data-doctor="${t.doctor}">
        <h3>${esc(t.text)}</h3>
        <p class="muted">${db.doctors.find(d => d.id === t.doctor).name}</p>
      </button>
      <span class="tag ${t.due === 'Overdue' ? 'red' : 'gray'}">${esc(t.due)}</span>
    </div>
  `).join('');
}

function tasks() {
  return `
    ${ui.newTask ? '' : `
      <div class="task-toolbar">
        <button class="primary task-fab" data-action="newtask">+ Create new task</button>
      </div>
    `}

    ${ui.newTask ? `
      <form id="new-task-form" class="panel">
        <h3>Create new task</h3>
        <label class="field">Task title
          <input id="task-title" name="title" required maxlength="200" placeholder="What needs to be done?">
        </label>
        <label class="field">Doctor
          <select id="task-doctor" name="doctor" required>
            <option value="">Select doctor</option>
            ${db.doctors.filter(d => !d.dnc).map(d => `<option value="${d.id}">${esc(d.name)}</option>`).join('')}
          </select>
        </label>
        <label class="field">Due date and time · IST
          <input id="task-due" name="due" type="datetime-local" required>
        </label>
        <p id="task-error" class="error" role="alert"></p>
        <div class="task-actions">
          <button type="submit" class="primary">Create task</button>
          <button type="button" class="secondary" data-action="canceltask">Cancel</button>
        </div>
      </form>
    ` : ''}

    <div class="panel">
      ${taskrows()}
    </div>
  `;
}

// --- SCREEN 6: CALLS QUEUE SCREEN ---
function calls() {
  return `
    <div class="panel">
      <h3>Doctor call queue</h3>
      ${db.doctors.filter(d => !d.dnc).map(d => `
        <button class="row" style="width:100%;text-align:left" data-doctor="${d.id}">
          <div>
            <h3>${d.name}</h3>
            <p class="muted">${d.specialty} · ${d.due}</p>
          </div>
          <span class="smalllink">Prepare →</span>
        </button>
      `).join('')}
    </div>
  `;
}

// --- SCREEN 7: WORKFLOW ARCHITECTURE GUIDE (Full screen & Modal) ---
function workflowGuide() {
  return `
    <div class="panel" style="margin-bottom:24px">
      <h2>Recruitment Workflow Architecture</h2>
      <p class="muted" style="margin-top:6px">
        Step-by-step lifecycle guiding medical talent acquisition agents from discovery to placement and scheduled outreach.
      </p>
    </div>

    <div class="workflow-flow">
      <div class="workflow-step-card">
        <div class="step-num">1</div>
        <div class="step-content">
          <h4>Phase 1: Candidate Triage & Qualification</h4>
          <p>
            Filter doctors by ownership (Mine vs Unclaimed), follow-up urgency, specialty, or location. Assess intent (Actively looking / Passively looking) and experience. DNC (Do Not Call) safeguards automatically block unconsented interactions.
          </p>
          <button class="step-action-btn" data-nav="Candidates">Open Candidates Screen →</button>
        </div>
      </div>

      <div class="workflow-step-card">
        <div class="step-num">2</div>
        <div class="step-content">
          <h4>Phase 2: Structured Call Preparation & Script Compliance</h4>
          <p>
            Launch the guided Call Workspace. Verify conversation convenience, explore current role & availability, and work through the 5-point talking points checklist. Live call notes are auto-saved to candidate scratchpad.
          </p>
          <button class="step-action-btn" data-nav="Calls">Open Calls Queue →</button>
        </div>
      </div>

      <div class="workflow-step-card">
        <div class="step-num">3</div>
        <div class="step-content">
          <h4>Phase 3: Kerala District Vacancy Matching</h4>
          <p>
            Correlate doctor specialty with open hospital positions across 14 Kerala districts (Ernakulam/Kochi, Thrissur, Kottayam, Kozhikode, Kannur, etc.). Review dynamic match scores (%) and compensation bands.
          </p>
          <button class="step-action-btn" data-doctor="d1" data-target-tab="Jobs">Explore Jobs Example (Dr. Ananya) →</button>
        </div>
      </div>

      <div class="workflow-step-card">
        <div class="step-num">4</div>
        <div class="step-content">
          <h4>Phase 4: Candidate Consent & Simulated Placement</h4>
          <p>
            Before submission, verify explicit candidate consent ("The doctor agreed to this action"). Choose between "Simulate apply on behalf" (official status NEW) or "Simulate request details" (exclusive to Elite vacancies). Track stages from Interview Scheduled to Offer Made.
          </p>
          <button class="step-action-btn" data-doctor="d1" data-target-job="j1">View Placement Action Sample →</button>
        </div>
      </div>

      <div class="workflow-step-card">
        <div class="step-num">5</div>
        <div class="step-content">
          <h4>Phase 5: Automated Task Follow-ups & Team Notes</h4>
          <p>
            If candidate requests "Call back later", enforce future IST datetime selection. The system auto-generates a linked Task and Outreach item. Completing tasks automatically marks linked outreach entries resolved.
          </p>
          <button class="step-action-btn" data-nav="Tasks">Open Tasks Screen →</button>
        </div>
      </div>
    </div>
  `;
}

// Modal overlay for quick workflow lookup from any screen
function workflowModal() {
  if (!ui.workflowModalOpen) return '';
  return `
    <div class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="modal-wf-title">
      <div class="modal-dialog">
        <div class="modal-header">
          <h3 id="modal-wf-title">Recruitment Workflow Guide</h3>
          <button class="modal-close" data-action="toggle-workflow" aria-label="Close workflow guide">✕</button>
        </div>
        ${workflowGuide()}
      </div>
    </div>
  `;
}

// ============================================================================
// 6. MAIN RENDER ROUTER
// ============================================================================
function render() {
  const d = doctor();
  const mainContent = ui.doctor
    ? ui.job
      ? jobView(d)
      : ui.call
        ? callView(d)
        : workspace(d)
    : ui.page === 'Candidates'
      ? list()
      : ui.page === 'Tasks'
        ? tasks()
        : ui.page === 'Workflow'
          ? workflowGuide()
          : calls();

  $('#app').innerHTML = nav() + `<main>${mainContent}</main>` + bottom() + workflowModal();
}

// ============================================================================
// 7. USER ACTION DISPATCHER
// ============================================================================
function act(action) {
  const d = doctor();

  if (action === 'toggle-workflow') {
    ui.workflowModalOpen = !ui.workflowModalOpen;
    render();
    return;
  }
  if (action === 'newtask') {
    ui.newTask = true;
    render();
    return;
  }
  if (action === 'canceltask') {
    ui.newTask = false;
    render();
    return;
  }
  if (action === 'account') {
    toast('Anjali K. · Demo account · Fictional data');
    return;
  }
  if (action === 'home') {
    ui.doctor = null;
    ui.page = 'Candidates';
    ui.job = null;
    ui.call = false;
  }
  if (action === 'filters') {
    ui.filters = !ui.filters;
  }
  if (action === 'back' || action === 'leavecall') {
    ui.call = false;
    ui.doctor = action === 'back' ? null : ui.doctor;
    ui.job = null;
  }
  if (action === 'closejob') {
    ui.job = null;
  }
  if (action === 'startcall') {
    if (d.dnc) return toast('Do not call: this doctor is blocked.');
    ui.job = null;
    ui.call = true;
    ui.calltab = 'Call notes';
  }
  if (['apply', 'request'].includes(action)) {
    const j = job(ui.job);
    let a = associated(d).find(a => a.job === j.id);

    if (d.dnc || !j.open || a?.official || (action === 'request' && (!j.elite || a))) {
      return toast('This action is not available.');
    }
    if (!$('#consent')?.checked) {
      return toast('Confirm that the doctor agreed first.');
    }

    if (!a) {
      a = {
        id: 'a' + crypto.randomUUID(),
        doctor: d.id,
        job: j.id,
        stage: action === 'apply' ? 'Applied' : 'Interested',
        official: action === 'apply' ? 'NEW' : null,
        comments: []
      };
      db.associated.push(a);
    } else {
      a.stage = 'Applied';
      a.official = 'NEW';
    }
    d.candidate = true;
    persist();
    toast(action === 'apply' ? 'Demo application saved. No messages sent.' : 'Demo details request saved. No messages sent.');
  }
  if (action === 'comment') {
    if (d.dnc) return;
    const val = $('#comment').value.trim();
    if (!val) return toast('Write a comment first.');
    associated(d).find(a => a.job === ui.job).comments.push(val);
    persist();
    toast('Internal comment saved.');
  }
  if (action === 'addtask') {
    if (d.dnc) return toast('Actions are blocked for this doctor.');
    const text = prompt('What is the next step for this doctor?');
    if (text?.trim()) {
      db.tasks.push({
        id: crypto.randomUUID(),
        doctor: d.id,
        text: text.trim(),
        due: 'Today',
        done: false
      });
      persist();
      toast('Task added.');
    }
  }
  if (action === 'savecall') {
    if (d.dnc) return toast('Do not call: saving is blocked.');
    const dr = draft(d);
    const f = dr.follow ? new Date(dr.follow + ':00+05:30') : null;

    if (!dr.outcome) {
      $('#callerror').textContent = 'Choose a call outcome.';
      return;
    }
    if (dr.outcome === 'Call back later' && !f) {
      $('#callerror').textContent = 'Choose a follow-up date and time.';
      return;
    }
    if (f && f <= new Date()) {
      $('#callerror').textContent = 'Follow-up must be in the future (India time).';
      return;
    }
    if (dr.outcome === 'Do not call' && f) {
      $('#callerror').textContent = 'Remove the follow-up before marking Do not call.';
      return;
    }

    const callid = crypto.randomUUID();
    let noteid = null;
    if (dr.text.trim()) {
      noteid = crypto.randomUUID();
      db.notes.unshift({
        id: noteid,
        doctor: d.id,
        text: dr.text.trim(),
        date: new Date().toLocaleString('en-IN', { timeZone: 'Asia/Kolkata' }) + ' IST'
      });
    }

    db.calls.unshift({
      id: callid,
      doctor: d.id,
      outcome: dr.outcome,
      date: new Date().toISOString(),
      trackingNoteId: noteid,
      scriptCoverage: { checked: dr.checks.length, total: points.length }
    });

    if (d.candidate && d.owner === 'Unclaimed') {
      d.owner = 'You';
    }
    if (dr.outcome === 'Do not call') {
      d.dnc = true;
      d.due = 'Do not call';
      d.next = 'Doctor requested no further contact';
    }

    if (f) {
      const id = crypto.randomUUID();
      const outid = crypto.randomUUID();
      db.tasks.filter(t => t.doctor === d.id && t.followup && !t.done).forEach(t => {
        t.done = true;
        const o = db.outreach.find(o => o.task === t.id);
        if (o) o.done = true;
      });

      db.tasks.push({
        id,
        doctor: d.id,
        text: 'Call follow-up with ' + d.name,
        due: f.toLocaleString('en-IN', { timeZone: 'Asia/Kolkata' }),
        at: f.toISOString(),
        done: false,
        followup: true
      });
      db.outreach.push({
        id: outid,
        task: id,
        doctor: d.id,
        at: f.toISOString(),
        done: false
      });
      d.next = 'Scheduled call follow-up';
      d.due = 'Upcoming';
    } else {
      const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date());
      db.tasks.filter(t => t.doctor === d.id && t.followup && !t.done).forEach(t => {
        const day = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata', year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date(t.at));
        if (day <= today) {
          t.done = true;
          const o = db.outreach.find(o => o.task === t.id);
          if (o) o.done = true;
        }
      });
    }

    delete db.drafts[d.id];
    persist();
    ui.call = false;
    ui.tab = 'History';
    toast(f ? 'Call saved · Follow-up task and outreach created.' : 'Call saved.');
  }

  render();
}

// ============================================================================
// 8. GLOBAL EVENT DELEGATION
// ============================================================================
const appEl = $('#app');
if (appEl) {
  appEl.addEventListener('click', e => {
  const b = e.target.closest('button');
  if (!b || (b.type === 'submit' && b.closest('form'))) return;

  if (b.dataset.location) {
    if (b.dataset.location === 'toggle') ui.locationOpen = !ui.locationOpen;
    else ui.districts = [];
    render();
    return;
  }
  if (b.dataset.district) {
    const x = b.dataset.district;
    ui.districts = ui.districts.includes(x)
      ? ui.districts.filter(v => v !== x)
      : [...ui.districts, x];
    render();
    return;
  }
  if (b.dataset.action) return act(b.dataset.action);

  if (b.dataset.nav) {
    ui.page = b.dataset.nav;
    ui.doctor = null;
    ui.job = null;
    ui.call = false;
    ui.workflowModalOpen = false;
  }
  if (b.dataset.doctor) {
    ui.doctor = b.dataset.doctor;
    ui.tab = b.dataset.targetTab || 'Overview';
    ui.job = b.dataset.targetJob || null;
    ui.call = false;
    ui.jobSearch = '';
    ui.jobMode = 'Recommended';
    ui.districts = [];
    ui.locationState = 'Kerala';
    ui.workflowModalOpen = false;
  }
  if (b.dataset.filter) ui.filter = b.dataset.filter;
  if (b.dataset.tab) ui.tab = b.dataset.tab;
  if (b.dataset.job) ui.job = b.dataset.job;
  if (b.dataset.calltab) ui.calltab = b.dataset.calltab;
  if (b.dataset.jobmode) ui.jobMode = b.dataset.jobmode;

  if (b.dataset.outcome) {
    draft(doctor()).outcome = b.dataset.outcome;
    persist();
  }
  if (b.dataset.complete) {
    const t = db.tasks.find(t => t.id === b.dataset.complete);
    t.done = true;
    const o = db.outreach.find(o => o.task === t.id);
    if (o) o.done = true;
    persist();
    toast('Task completed. Linked outreach updated.');
  }

  render();
  if (b.dataset.doctor || b.dataset.job || b.dataset.nav) window.scrollTo(0, 0);
});

appEl.addEventListener('input', e => {
  if (e.target.id === 'search' || e.target.id === 'jobsearch') {
    const id = e.target.id;
    const pos = e.target.selectionStart;
    ui[id === 'search' ? 'search' : 'jobSearch'] = e.target.value;
    render();
    $('#' + id)?.focus();
    $('#' + id)?.setSelectionRange(pos, pos);
  }
  if (e.target.id === 'callnotes') {
    draft(doctor()).text = e.target.value;
    persist();
  }
});

appEl.addEventListener('change', e => {
  if (e.target.id === 'location-state') {
    ui.locationState = e.target.value;
    ui.districts = [];
    render();
  }
  if (e.target.id === 'specialty') {
    ui.specialty = e.target.value;
    render();
  }
  if (e.target.id === 'candidateonly') {
    ui.onlyCandidates = e.target.checked;
    render();
  }
  if (e.target.id === 'follow') {
    draft(doctor()).follow = e.target.value;
    persist();
  }
  if (e.target.dataset.point) {
    const dr = draft(doctor());
    const p = +e.target.dataset.point;
    dr.checks = e.target.checked ? [...new Set([...dr.checks, p])] : dr.checks.filter(x => x !== p);
    persist();
  }
  if (e.target.id === 'stage' && e.target.value) {
    const d = doctor();
    const a = associated(d).find(a => a.job === ui.job);
    if (d.dnc) return;
    const s = e.target.value;
    if (s === 'Application Withdrawn' || (a.official === 'SHORTLISTED' && ['Interview scheduled', 'Offer made'].includes(s))) {
      a.stage = s;
      persist();
      toast('Tracking stage updated. Official status unchanged.');
      render();
    }
  }
});

appEl.addEventListener('submit', e => {
  if (e.target.id !== 'new-task-form') return;
  e.preventDefault();

  const title = $('#task-title').value.trim();
  const doctorId = $('#task-doctor').value;
  const raw = $('#task-due').value;

  const d = db.doctors.find(d => d.id === doctorId);
  const at = raw ? new Date(raw + ':00+05:30') : null;

  const error = !title
    ? 'Enter a task title.'
    : !d
      ? 'Select a doctor.'
      : d.dnc
        ? 'Actions are blocked for this doctor.'
        : !at || !Number.isFinite(at.getTime())
          ? 'Choose a valid due date and time.'
          : at <= new Date()
            ? 'Choose a future date and time.'
            : '';

  if (error) {
    $('#task-error').textContent = error;
    return;
  }

  db.tasks.push({
    id: crypto.randomUUID(),
    doctor: doctorId,
    text: title,
    due: at.toLocaleString('en-IN', { timeZone: 'Asia/Kolkata' }) + ' IST',
    at: at.toISOString(),
    done: false,
    assignedTo: 'You'
  });

  persist();
  ui.newTask = false;
  render();
  toast('Task created.');
});
}

// ============================================================================
// 9. NATIVE ANDROID HARDWARE BACK-STACK BRIDGE
// ============================================================================
window.ansalAndroidBack = function() {
  if (ui.workflowModalOpen) {
    ui.workflowModalOpen = false;
    render();
    return true;
  }
  if (ui.job) {
    ui.job = null;
    render();
    return true;
  }
  if (ui.call) {
    ui.call = false;
    render();
    return true;
  }
  if (ui.doctor) {
    ui.doctor = null;
    render();
    return true;
  }
  if (ui.page !== 'Candidates') {
    ui.page = 'Candidates';
    render();
    return true;
  }
  return false;
};

// Initial Mount
render();
