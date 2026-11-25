import 'package:flutter/material.dart';
import '../data/seed_data.dart';
import '../models/doctor.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/breadcrumbs_bar.dart';

class CallWorkspaceScreen extends StatefulWidget {
  final Doctor doctor;
  final AppState state;

  const CallWorkspaceScreen({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  State<CallWorkspaceScreen> createState() => _CallWorkspaceScreenState();
}

class _CallWorkspaceScreenState extends State<CallWorkspaceScreen> {
  late final TextEditingController _notesCtrl;
  String? _selectedOutcome;
  DateTime? _followUpTime;
  final Set<int> _checkedPoints = {};
  bool _isSaving = false;
  bool _showPastTimeError = false;
  String _activePreset = 'Tomorrow 10:00 AM';

  @override
  void initState() {
    super.initState();
    final draft = widget.state.draftFor(widget.doctor.id);
    _notesCtrl = TextEditingController(text: draft.text);
    _selectedOutcome = draft.outcome.isNotEmpty ? draft.outcome : null;
    _followUpTime = draft.followUp;
    _checkedPoints.addAll(draft.checks);

    // Auto-save notes into draft as associate types
    _notesCtrl.addListener(_persistDraft);
  }

  void _persistDraft() {
    final draft = widget.state.draftFor(widget.doctor.id);
    draft.text = _notesCtrl.text;
    draft.outcome = _selectedOutcome ?? '';
    draft.followUp = _followUpTime;
    draft.checks = _checkedPoints;
  }

  @override
  void dispose() {
    _persistDraft();
    _notesCtrl.removeListener(_persistDraft);
    _notesCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String preset) {
    final now = DateTime.now();
    DateTime newTime;
    switch (preset) {
      case 'Today 5:00 PM':
        newTime = DateTime(now.year, now.month, now.day, 17, 0);
        if (newTime.isBefore(now)) {
          newTime = now.add(const Duration(hours: 2));
        }
        break;
      case 'Tomorrow 10:00 AM':
        newTime = DateTime(now.year, now.month, now.day + 1, 10, 0);
        break;
      case 'In 3 Days':
        newTime = DateTime(now.year, now.month, now.day + 3, 10, 0);
        break;
      case 'Next Week':
        newTime = DateTime(now.year, now.month, now.day + 7, 10, 0);
        break;
      default:
        return;
    }

    setState(() {
      _activePreset = preset;
      _followUpTime = newTime;
      _showPastTimeError = false;
      _persistDraft();
    });
  }

  Future<void> _pickCustomDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _followUpTime != null && _followUpTime!.isAfter(now)
          ? _followUpTime!
          : now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final initialTime = _followUpTime != null
          ? TimeOfDay(hour: _followUpTime!.hour, minute: _followUpTime!.minute)
          : const TimeOfDay(hour: 10, minute: 0);

      final time = await showTimePicker(
        context: context,
        initialTime: initialTime,
      );

      if (time != null && mounted) {
        final combined = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );

        if (combined.isBefore(DateTime.now())) {
          setState(() {
            _showPastTimeError = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Follow-up time cannot be in the past.'),
              backgroundColor: Colors.redAccent,
            ),
          );
        } else {
          setState(() {
            _followUpTime = combined;
            _activePreset = 'Custom';
            _showPastTimeError = false;
            _persistDraft();
          });
        }
      }
    }
  }

  void _handleSaveCall() {
    if (_isSaving) return;

    if (_selectedOutcome == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a call outcome before saving.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedOutcome == 'Call back later') {
      if (_followUpTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a follow-up date and time.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (_followUpTime!.isBefore(DateTime.now())) {
        setState(() => _showPastTimeError = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Follow-up time cannot be in the past. Please select a future time.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
    }

    setState(() => _isSaving = true);

    try {
      final success = widget.state.saveCall(
        widget.doctor,
        _selectedOutcome!,
        _notesCtrl.text.trim(),
        _checkedPoints,
        _selectedOutcome == 'Call back later' ? _followUpTime : null,
      );

      if (success) {
        final activeAssocs = widget.state.associatedFor(widget.doctor.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Call successfully logged for ${widget.doctor.name}.'),
            backgroundColor: AppTheme.primary,
            action: activeAssocs.isNotEmpty
                ? SnackBarAction(
                    label: 'Open Associated Job',
                    textColor: Colors.white,
                    onPressed: () =>
                        widget.state.selectAssociatedJob(activeAssocs.first),
                  )
                : null,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save call: Doctor is marked Do Not Call.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Call saved, but a follow-up task error occurred: $e'),
          backgroundColor: Colors.orange,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final state = widget.state;
    final previousNotes =
        state.notes.where((n) => n.doctorId == doctor.id).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumbs Navigation
          BreadcrumbsBar(
            doctor: doctor,
            isInCall: true,
            onHome: () => state.selectDoctor(null),
            onDoctor: state.leaveCall,
          ),

          // Return Link with Draft Safety Notice
          GestureDetector(
            onTap: state.leaveCall,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(Icons.arrow_back, size: 14, color: AppTheme.textMuted),
                  SizedBox(width: 4),
                  Text(
                    'Candidate workspace · Draft safely retained',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // SEQUENCE 1: Doctor Details & Already-on-file Notes
          _buildDoctorDetailsCard(doctor),
          const SizedBox(height: 12),
          _buildAlreadyOnFileNotesCard(previousNotes),
          const SizedBox(height: 12),

          // SEQUENCE 2: Talking Points Checklist
          _buildTalkingPointsCard(),
          const SizedBox(height: 12),

          // SEQUENCE 3: Call Notes Entry
          _buildCallNotesCard(),
          const SizedBox(height: 12),

          // SEQUENCE 4: Call Outcome Selection
          _buildCallOutcomeCard(),
          const SizedBox(height: 12),

          // SEQUENCE 5 & 6: Follow-up Date/Time (Shown only when required)
          if (_selectedOutcome == 'Call back later') ...[
            _buildFollowUpPickerCard(),
            const SizedBox(height: 12),
          ],

          // SEQUENCE 7: Single Save Call Button with Confirmation
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _handleSaveCall,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.check, size: 18),
            label: Text(
              _isSaving ? 'Saving Call...' : 'Save Call Log',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // 1A. Doctor Details Card
  Widget _buildDoctorDetailsCard(Doctor doc) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFE8F0E9),
                child: Text(
                  doc.initials,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF456A54),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            doc.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (doc.dnc) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.tagRedBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'DNC',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.tagRedText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${doc.specialty} · ${doc.place}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F6F2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  doc.owner == 'You' ? 'Owned by You' : doc.owner,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 18, color: Color(0xFFF0F4F2)),
          Row(
            children: [
              const Icon(Icons.explore_outlined,
                  size: 13, color: AppTheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Preferences: ${doc.preference} · Intent: ${doc.intent} (${doc.experience})',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 1B. Already-on-file Notes Card
  Widget _buildAlreadyOnFileNotesCard(List<dynamic> previousNotes) {
    return Container(
      padding: const EdgeInsets.all(16),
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
              const Row(
                children: [
                  Icon(Icons.history_edu_outlined,
                      size: 16, color: AppTheme.primary),
                  SizedBox(width: 6),
                  Text(
                    'Already On File',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                '${previousNotes.length} note(s)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (previousNotes.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FBFA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'No previous conversation notes on file for this candidate.',
                style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
            )
          else
            ...previousNotes.take(3).map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FBFA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFEEF2F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.date,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          n.text,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textPrimary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  // 2. Talking Points Checklist Card
  Widget _buildTalkingPointsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
              const Row(
                children: [
                  Icon(Icons.checklist_rounded,
                      size: 16, color: AppTheme.primary),
                  SizedBox(width: 6),
                  Text(
                    'Talking Points Checklist',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: _checkedPoints.length == SeedData.talkingPoints.length
                      ? const Color(0xFFDFF5EE)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_checkedPoints.length} / ${SeedData.talkingPoints.length} covered',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color:
                        _checkedPoints.length == SeedData.talkingPoints.length
                            ? AppTheme.primary
                            : AppTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(SeedData.talkingPoints.length, (i) {
            final text = SeedData.talkingPoints[i];
            final checked = _checkedPoints.contains(i);
            return InkWell(
              onTap: () {
                setState(() {
                  if (checked) {
                    _checkedPoints.remove(i);
                  } else {
                    _checkedPoints.add(i);
                  }
                  _persistDraft();
                });
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      checked ? Icons.check_box : Icons.check_box_outline_blank,
                      size: 20,
                      color:
                          checked ? AppTheme.primary : const Color(0xFFCBD5E1),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              checked ? FontWeight.w600 : FontWeight.normal,
                          color: checked
                              ? AppTheme.textPrimary
                              : AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // 3. Call Notes Card
  Widget _buildCallNotesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.edit_note, size: 16, color: AppTheme.primary),
              SizedBox(width: 6),
              Text(
                'Call Notes',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesCtrl,
            maxLines: 4,
            decoration: InputDecoration(
              hintText:
                  'Enter call notes...\n• Current situation & availability\n• Desired roles & expectations\n• Agreed next steps',
              hintStyle:
                  const TextStyle(fontSize: 12, color: AppTheme.textMuted),
              filled: true,
              fillColor: const Color(0xFFF9FBFA),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: AppTheme.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '✓ Notes are automatically preserved while navigating.',
            style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  // 4. Call Outcome Selection Card
  Widget _buildCallOutcomeCard() {
    final outcomes = [
      _OutcomeOption('Connected', Icons.check_circle_outline,
          AppTheme.tagGreenText, const Color(0xFFDFF5EE)),
      _OutcomeOption('Call back later', Icons.update, const Color(0xFFD97706),
          const Color(0xFFFEF3C7)),
      _OutcomeOption('Not reachable', Icons.phone_missed,
          const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
      _OutcomeOption('Wrong number', Icons.phone_disabled,
          const Color(0xFF64748B), const Color(0xFFF1F5F9)),
      _OutcomeOption('Not interested', Icons.thumb_down_outlined,
          const Color(0xFF78716C), const Color(0xFFF5F5F4)),
      _OutcomeOption('Do not call', Icons.do_not_disturb_on,
          AppTheme.tagRedText, AppTheme.tagRedBg),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.call_end_outlined, size: 16, color: AppTheme.primary),
              SizedBox(width: 6),
              Text(
                'Select Call Outcome',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: outcomes.map((option) {
              final isSelected = _selectedOutcome == option.label;
              return ChoiceChip(
                avatar: Icon(
                  option.icon,
                  size: 15,
                  color: isSelected ? option.color : AppTheme.textMuted,
                ),
                label: Text(option.label),
                selected: isSelected,
                selectedColor: option.bgColor,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? option.color : AppTheme.textPrimary,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedOutcome = option.label;
                    if (option.label != 'Call back later') {
                      _showPastTimeError = false;
                    } else if (_followUpTime == null) {
                      _applyPreset('Tomorrow 10:00 AM');
                    }
                    _persistDraft();
                  });
                },
              );
            }).toList(),
          ),
          if (_selectedOutcome == 'Do not call') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.tagRedBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 16, color: AppTheme.tagRedText),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Warning: Candidate will be flagged DNC. Future outreach actions will be locked.',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.tagRedText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 5 & 6. Follow-up Date/Time Card (Shown only when required)
  Widget _buildFollowUpPickerCard() {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    final dateDisplay = _followUpTime != null
        ? '${_followUpTime!.day} ${months[_followUpTime!.month - 1]} ${_followUpTime!.year}'
        : 'Select Date';
    final timeDisplay = _followUpTime != null
        ? '${_followUpTime!.hour > 12 ? _followUpTime!.hour - 12 : (_followUpTime!.hour == 0 ? 12 : _followUpTime!.hour)}:${_followUpTime!.minute.toString().padLeft(2, '0')} ${_followUpTime!.hour >= 12 ? 'PM' : 'AM'} IST'
        : 'Select Time';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.event_available, size: 16, color: Color(0xFFB45309)),
              SizedBox(width: 6),
              Text(
                'Schedule Follow-Up (Required for "Call back later")',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF92400E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'QUICK PRESETS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF92400E),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              'Today 5:00 PM',
              'Tomorrow 10:00 AM',
              'In 3 Days',
              'Next Week',
            ].map((preset) {
              final isSelected = _activePreset == preset;
              return ChoiceChip(
                label: Text(preset, style: const TextStyle(fontSize: 11)),
                selected: isSelected,
                selectedColor: const Color(0xFFFDE68A),
                labelStyle: TextStyle(
                  color: isSelected
                      ? const Color(0xFF78350F)
                      : const Color(0xFF92400E),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                onSelected: (_) => _applyPreset(preset),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickCustomDateTime,
                  icon: const Icon(Icons.calendar_today_outlined,
                      size: 14, color: Color(0xFF92400E)),
                  label: Text(
                    dateDisplay,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF78350F),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFCD34D)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickCustomDateTime,
                  icon: const Icon(Icons.access_time,
                      size: 14, color: Color(0xFF92400E)),
                  label: Text(
                    timeDisplay,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF78350F),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFCD34D)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
          if (_showPastTimeError) ...[
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(Icons.error_outline, size: 14, color: Colors.redAccent),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Invalid schedule: Follow-up date and time must be in the future.',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OutcomeOption {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;

  _OutcomeOption(this.label, this.icon, this.color, this.bgColor);
}
