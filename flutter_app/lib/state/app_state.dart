import 'package:flutter/foundation.dart';
import '../models/doctor.dart';
import '../models/job.dart';
import '../models/associated_job.dart';
import '../models/task_item.dart';
import '../models/call_record.dart';
import '../data/seed_data.dart';

class CallDraft {
  String text;
  String outcome;
  DateTime? followUp;
  Set<int> checks;

  CallDraft({
    this.text = '',
    this.outcome = '',
    this.followUp,
    Set<int>? checks,
  }) : checks = checks ?? {};
}

class AppState extends ChangeNotifier {
  late List<Doctor> _doctors;
  late List<Job> _jobs;
  late List<AssociatedJob> _associated;
  late List<TaskItem> _tasks;
  late List<CallRecord> _calls;
  late List<NoteRecord> _notes;

  // Active Screen & Routing State
  int _activeNavIndex = 0; // 0: Candidates, 1: Tasks, 2: Calls, 3: Workflow
  Doctor? _selectedDoctor;
  Job? _selectedJob;
  bool _isInCall = false;
  String _activeWorkspaceTab =
      'Overview'; // 'Overview', 'Jobs', 'Applications', 'History'
  String _activeCallTab = 'Call notes';

  // Filters
  String _filterOwnership =
      'All doctors'; // 'All doctors', 'Mine', 'Unclaimed', 'Follow-up due', 'Never called'
  String _selectedSpecialty = 'All specialties';
  String _candidateSearchQuery = '';
  bool _onlyCandidates = false;

  // Job Filters
  String _jobMode = 'Recommended'; // 'Recommended' | 'Search all jobs'
  String _jobSearchQuery = '';
  final Set<String> _selectedDistricts = {};
  bool _districtMenuOpen = false;

  // Drafts per doctor
  final Map<String, CallDraft> _drafts = {};

  AppState() {
    _loadInitialData();
  }

  void _loadInitialData() {
    _doctors = SeedData.getDoctors();
    _jobs = SeedData.getJobs();
    _associated = SeedData.getAssociatedJobs();
    _tasks = SeedData.getTasks();
    _calls = [];
    _notes = SeedData.getNotes();
  }

  // Getters
  List<Doctor> get doctors => List.unmodifiable(_doctors);
  List<Job> get jobs => List.unmodifiable(_jobs);
  List<AssociatedJob> get associatedJobs => List.unmodifiable(_associated);
  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  List<CallRecord> get calls => List.unmodifiable(_calls);
  List<NoteRecord> get notes => List.unmodifiable(_notes);

  int get activeNavIndex => _activeNavIndex;
  Doctor? get selectedDoctor => _selectedDoctor;
  Job? get selectedJob => _selectedJob;
  bool get isInCall => _isInCall;
  String get activeWorkspaceTab => _activeWorkspaceTab;
  String get activeCallTab => _activeCallTab;

  String get filterOwnership => _filterOwnership;
  String get selectedSpecialty => _selectedSpecialty;
  String get candidateSearchQuery => _candidateSearchQuery;
  bool get onlyCandidates => _onlyCandidates;

  String get jobMode => _jobMode;
  String get jobSearchQuery => _jobSearchQuery;
  Set<String> get selectedDistricts => Set.unmodifiable(_selectedDistricts);
  bool get districtMenuOpen => _districtMenuOpen;

  CallDraft draftFor(String doctorId) =>
      _drafts.putIfAbsent(doctorId, () => CallDraft());

  // Statistics & KPI Metrics (Recruitment Command Center & Priority Queue)
  int get candidateCount => _doctors.where((d) => d.candidate).length;
  int get openFollowUpCount => _tasks.where((t) => !t.done).length;
  int get activeAssociatedJobsCount => _associated
      .where((a) =>
          !['Joined', 'Dropped', 'Application Withdrawn'].contains(a.stage))
      .length;
  int get callsDueTodayCount =>
      _doctors.where((d) => !d.dnc && d.due == 'Due today').length;
  int get followUpsDueCount => _tasks.where((t) => !t.done).length;
  int get hotLeadsCount =>
      _doctors.where((d) => !d.dnc && d.intent == 'Actively looking').length;
  int get activeApplicationsCount => _associated
      .where((a) =>
          !['Joined', 'Dropped', 'Application Withdrawn'].contains(a.stage))
      .length;
  int get unclaimedCount =>
      _doctors.where((d) => d.owner == 'Unclaimed').length;
  int get newCandidatesCount => _doctors
      .where((d) =>
          !d.dnc &&
          (d.due == 'Never called' || !_calls.any((c) => c.doctorId == d.id)))
      .length;

  bool get hasActiveFilters =>
      _filterOwnership != 'All doctors' ||
      _selectedSpecialty != 'All specialties' ||
      _candidateSearchQuery.trim().isNotEmpty ||
      _onlyCandidates;

  int? topMatchScoreFor(Doctor doc) {
    final associated = associatedFor(doc.id);
    if (associated.isNotEmpty) {
      final scores = associated
          .map((a) => _jobs
              .cast<Job?>()
              .firstWhere((j) => j?.id == a.jobId, orElse: () => null)
              ?.score)
          .whereType<int>();
      if (scores.isNotEmpty) {
        return scores.reduce((a, b) => a > b ? a : b);
      }
    }
    final specialtyJobs = _jobs.where((j) =>
        j.open && j.specialty.toLowerCase() == doc.specialty.toLowerCase());
    if (specialtyJobs.isNotEmpty) {
      return specialtyJobs.map((j) => j.score).reduce((a, b) => a > b ? a : b);
    }
    return null;
  }

  List<Doctor> get filteredDoctors {
    return _doctors.where((d) {
      if (_onlyCandidates && !d.candidate) return false;
      if (_selectedSpecialty != 'All specialties' &&
          d.specialty != _selectedSpecialty) return false;

      final query = _candidateSearchQuery.trim().toLowerCase();
      if (query.isNotEmpty) {
        final matches =
            '${d.name} ${d.specialty} ${d.place}'.toLowerCase().contains(query);
        if (!matches) return false;
      }

      switch (_filterOwnership) {
        case 'Mine':
          return d.owner == 'You';
        case 'Unclaimed':
          return d.owner == 'Unclaimed';
        case 'Follow-up due':
          return ['Due today', 'Overdue'].contains(d.due);
        case 'Calls due today':
          return !d.dnc && d.due == 'Due today';
        case 'Never called':
          return !_calls.any((c) => c.doctorId == d.id);
        case 'Hot leads':
          return !d.dnc && d.intent == 'Actively looking';
        case 'Plus candidates':
          return d.plus;
        case 'Do not call':
          return d.dnc;
        case 'Active applications':
          return _associated.any((a) =>
              a.doctorId == d.id &&
              !['Joined', 'Dropped', 'Application Withdrawn']
                  .contains(a.stage));
        default:
          return true;
      }
    }).toList();
  }

  List<Job> filteredJobsFor(Doctor doctor) {
    return _jobs.where((j) {
      if (_jobMode == 'Recommended' && j.specialty != doctor.specialty)
        return false;
      if (_selectedDistricts.isNotEmpty &&
          !_selectedDistricts.contains(j.effectiveDistrict)) return false;

      final query = _jobSearchQuery.trim().toLowerCase();
      if (query.isNotEmpty) {
        final matches = '${j.title} ${j.hospital} ${j.place} ${j.id}'
            .toLowerCase()
            .contains(query);
        if (!matches) return false;
      }
      return true;
    }).toList();
  }

  List<AssociatedJob> associatedFor(String doctorId) {
    return _associated.where((a) => a.doctorId == doctorId).toList();
  }

  // Actions
  void setNavIndex(int index) {
    _activeNavIndex = index;
    _selectedDoctor = null;
    _selectedJob = null;
    _isInCall = false;
    notifyListeners();
  }

  void selectDoctor(Doctor? doc,
      {String targetTab = 'Overview', Job? targetJob}) {
    _selectedDoctor = doc;
    _activeWorkspaceTab = targetTab;
    _selectedJob = targetJob;
    _isInCall = false;
    _selectedDistricts.clear();
    _jobSearchQuery = '';
    notifyListeners();
  }

  void selectJob(Job? job) {
    _selectedJob = job;
    notifyListeners();
  }

  void setWorkspaceTab(String tab) {
    _activeWorkspaceTab = tab;
    notifyListeners();
  }

  void setCallTab(String tab) {
    _activeCallTab = tab;
    notifyListeners();
  }

  void startCall() {
    if (_selectedDoctor != null && !_selectedDoctor!.dnc) {
      _selectedJob = null;
      _isInCall = true;
      _activeCallTab = 'Call notes';
      notifyListeners();
    }
  }

  void leaveCall() {
    _isInCall = false;
    notifyListeners();
  }

  void setOwnershipFilter(String filter) {
    _filterOwnership = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _candidateSearchQuery = query;
    notifyListeners();
  }

  void setSpecialty(String specialty) {
    _selectedSpecialty = specialty;
    notifyListeners();
  }

  void clearAllFilters() {
    _filterOwnership = 'All doctors';
    _selectedSpecialty = 'All specialties';
    _candidateSearchQuery = '';
    _onlyCandidates = false;
    notifyListeners();
  }

  void addDoctor({
    required String name,
    required String specialty,
    required String place,
    required String experience,
    String preference = 'Kochi, Thrissur',
    bool isCandidate = true,
    bool plus = false,
  }) {
    final cleanName = name.trim();
    final initials = cleanName
        .split(' ')
        .where((s) =>
            s.isNotEmpty && s.toLowerCase() != 'dr.' && s.toLowerCase() != 'dr')
        .map((s) => s[0].toUpperCase())
        .take(2)
        .join();

    final newDoc = Doctor(
      id: 'd_${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName.startsWith('Dr.') ? cleanName : 'Dr. $cleanName',
      specialty: specialty.trim(),
      place: place.trim(),
      initials: initials.isNotEmpty ? initials : 'DR',
      owner: 'You',
      plus: plus,
      verified: true,
      next: 'Initial intake conversation',
      due: 'Due today',
      intent: 'Actively looking',
      experience: experience.trim(),
      preference: preference.trim(),
      candidate: isCandidate,
    );

    _doctors.insert(0, newDoc);
    notifyListeners();
  }

  void toggleOnlyCandidates(bool val) {
    _onlyCandidates = val;
    notifyListeners();
  }

  void setJobMode(String mode) {
    _jobMode = mode;
    notifyListeners();
  }

  void setJobSearch(String query) {
    _jobSearchQuery = query;
    notifyListeners();
  }

  void toggleDistrictMenu() {
    _districtMenuOpen = !_districtMenuOpen;
    notifyListeners();
  }

  void toggleDistrict(String district) {
    if (_selectedDistricts.contains(district)) {
      _selectedDistricts.remove(district);
    } else {
      _selectedDistricts.add(district);
    }
    notifyListeners();
  }

  void clearDistricts() {
    _selectedDistricts.clear();
    notifyListeners();
  }

  // Workflows: Apply / Request Details
  bool simulateApply(Doctor doc, Job job, bool consent) {
    if (doc.dnc || !job.open || !consent) return false;

    final existing = _associated.cast<AssociatedJob?>().firstWhere(
          (a) => a?.doctorId == doc.id && a?.jobId == job.id,
          orElse: () => null,
        );

    if (existing != null) {
      if (existing.official != null) return false; // Already applied
      existing.stage = 'Applied';
      existing.official = 'NEW';
    } else {
      _associated.add(AssociatedJob(
        id: 'a_${DateTime.now().millisecondsSinceEpoch}',
        doctorId: doc.id,
        jobId: job.id,
        stage: 'Applied',
        official: 'NEW',
      ));
    }

    doc.candidate = true;
    notifyListeners();
    return true;
  }

  bool simulateRequestDetails(Doctor doc, Job job, bool consent) {
    if (doc.dnc || !job.open || !job.elite || !consent) return false;

    final existing = _associated.cast<AssociatedJob?>().firstWhere(
          (a) => a?.doctorId == doc.id && a?.jobId == job.id,
          orElse: () => null,
        );
    if (existing != null) return false;

    _associated.add(AssociatedJob(
      id: 'a_${DateTime.now().millisecondsSinceEpoch}',
      doctorId: doc.id,
      jobId: job.id,
      stage: 'Interested',
      official: null,
    ));

    doc.candidate = true;
    notifyListeners();
    return true;
  }

  void updateTrackingStage(AssociatedJob assoc, String newStage) {
    assoc.stage = newStage;
    notifyListeners();
  }

  void addComment(AssociatedJob assoc, String comment) {
    if (comment.trim().isNotEmpty) {
      assoc.comments.add(comment.trim());
      notifyListeners();
    }
  }

  // Call Outcomes & Follow-up Scheduler
  bool saveCall(Doctor doc, String outcome, String notes, Set<int> checks,
      DateTime? followUp) {
    if (doc.dnc) return false;

    final callId = 'c_${DateTime.now().millisecondsSinceEpoch}';
    String? noteId;

    if (notes.trim().isNotEmpty) {
      noteId = 'n_${DateTime.now().millisecondsSinceEpoch}';
      _notes.insert(
          0,
          NoteRecord(
            id: noteId,
            doctorId: doc.id,
            text: notes.trim(),
            date: '${DateTime.now().toLocal()} IST',
          ));
    }

    _calls.insert(
        0,
        CallRecord(
          id: callId,
          doctorId: doc.id,
          outcome: outcome,
          date: DateTime.now(),
          trackingNoteId: noteId,
          checkedPoints: checks.length,
          totalPoints: SeedData.talkingPoints.length,
        ));

    if (doc.candidate && doc.owner == 'Unclaimed') {
      doc.owner = 'You';
    }

    if (outcome == 'Do not call') {
      doc.dnc = true;
      doc.due = 'Do not call';
      doc.next = 'Doctor requested no further contact';
    }

    if (followUp != null) {
      final taskId = 't_${DateTime.now().millisecondsSinceEpoch}';
      // Complete old followups for this doctor
      for (final t in _tasks
          .where((t) => t.doctorId == doc.id && t.followup && !t.done)) {
        t.done = true;
      }

      _tasks.add(TaskItem(
        id: taskId,
        doctorId: doc.id,
        text: 'Call follow-up with ${doc.name}',
        due: '${followUp.toLocal()} IST',
        dueAt: followUp,
        followup: true,
      ));

      doc.next = 'Scheduled call follow-up';
      doc.due = 'Upcoming';
    }

    _drafts.remove(doc.id);
    _isInCall = false;
    _activeWorkspaceTab = 'History';
    notifyListeners();
    return true;
  }

  void createTask(String doctorId, String title, DateTime dueAt) {
    _tasks.add(TaskItem(
      id: 't_${DateTime.now().millisecondsSinceEpoch}',
      doctorId: doctorId,
      text: title,
      due: '${dueAt.toLocal()} IST',
      dueAt: dueAt,
    ));
    notifyListeners();
  }

  void completeTask(String taskId) {
    final t = _tasks
        .cast<TaskItem?>()
        .firstWhere((t) => t?.id == taskId, orElse: () => null);
    if (t != null) {
      t.done = true;
      notifyListeners();
    }
  }

  /// Replicates window.ansalAndroidBack() state unwinding
  bool handleHardwareBack() {
    if (_selectedJob != null) {
      _selectedJob = null;
      notifyListeners();
      return true;
    }
    if (_isInCall) {
      _isInCall = false;
      notifyListeners();
      return true;
    }
    if (_selectedDoctor != null) {
      _selectedDoctor = null;
      notifyListeners();
      return true;
    }
    if (_activeNavIndex != 0) {
      _activeNavIndex = 0;
      notifyListeners();
      return true;
    }
    return false; // Show exit dialog
  }
}
