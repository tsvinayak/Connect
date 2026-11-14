import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/doctor.dart';
import '../state/app_state.dart';
import '../data/seed_data.dart';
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
  late TextEditingController _notesCtrl;
  String? _selectedOutcome;
  DateTime? _followUpTime;
  final Set<int> _checkedPoints = {};

  @override
  void initState() {
    super.initState();
    final draft = widget.state.draftFor(widget.doctor.id);
    _notesCtrl = TextEditingController(text: draft.text);
    _selectedOutcome = draft.outcome.isNotEmpty ? draft.outcome : null;
    _followUpTime = draft.followUp;
    _checkedPoints.addAll(draft.checks);
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final doctor = widget.doctor;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumbs
          BreadcrumbsBar(
            doctor: doctor,
            isInCall: true,
            onHome: () => state.selectDoctor(null),
            onDoctor: state.leaveCall,
          ),

          // Leave Call Button
          GestureDetector(
            onTap: state.leaveCall,
            child: const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                '← Candidate workspace · draft retained',
                style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),

          // Call Simulation Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF183E37),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.radio_button_checked,
                    color: Colors.greenAccent, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CALL WORKSPACE · SIMULATION',
                        style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.5,
                            color: Color(0xFF9FC4B9),
                            fontWeight: FontWeight.w700),
                      ),
                      Text(
                        doctor.name,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(doctor.specialty,
                      style:
                          const TextStyle(fontSize: 10, color: Colors.white)),
                  backgroundColor: AppTheme.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Talking Points Script Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Talking points',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(
                      '${_checkedPoints.length} / ${SeedData.talkingPoints.length}',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...List.generate(SeedData.talkingPoints.length, (i) {
                  final text = SeedData.talkingPoints[i];
                  final checked = _checkedPoints.contains(i);
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: checked,
                    activeColor: AppTheme.primary,
                    title: Text(text,
                        style: TextStyle(
                            fontSize: 13,
                            color: checked
                                ? AppTheme.textPrimary
                                : AppTheme.textMuted)),
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _checkedPoints.add(i);
                        } else {
                          _checkedPoints.remove(i);
                        }
                      });
                    },
                  );
                }),
                const SizedBox(height: 14),

                // Conversation Notes Scratchpad
                const Text('Conversation notes',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        'Situation: Where is the doctor now?\nWants: What are they looking for?\nNext step: What did you agree?',
                    hintStyle: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted),
                    filled: true,
                    fillColor: AppTheme.surfaceMuted,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppTheme.border)),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                    'Draft saved while you browse jobs and applications.',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Record Conversation Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Record the conversation',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text(
                    'Calls are made outside this prototype. No call is placed here.',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                const SizedBox(height: 14),

                // Outcome Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Connected',
                    'Call back later',
                    'Not reachable',
                    'Wrong number',
                    'Not interested',
                    'Do not call',
                  ].map((o) {
                    final selected = _selectedOutcome == o;
                    return ChoiceChip(
                      label: Text(o,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500)),
                      selected: selected,
                      selectedColor: o == 'Do not call'
                          ? AppTheme.tagRedBg
                          : const Color(0xFFDFF5EE),
                      labelStyle: TextStyle(
                        color: selected
                            ? (o == 'Do not call'
                                ? AppTheme.tagRedText
                                : AppTheme.primary)
                            : AppTheme.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _selectedOutcome = o),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Follow-up Time Picker (Required for 'Call back later')
                if (_selectedOutcome == 'Call back later') ...[
                  const Text('Next follow-up (IST)',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.schedule, size: 16),
                    label: Text(
                      _followUpTime != null
                          ? '${_followUpTime!.toLocal()} IST'
                          : 'Pick Date & Time',
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.now().add(const Duration(days: 1)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null && context.mounted) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: const TimeOfDay(hour: 10, minute: 0),
                        );
                        if (time != null) {
                          setState(() {
                            _followUpTime = DateTime(date.year, date.month,
                                date.day, time.hour, time.minute);
                          });
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 4),
                  const Text(
                      'Required for "Call back later". Creates a linked task and outreach entry.',
                      style:
                          TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  const SizedBox(height: 12),
                ],

                // Save Simulated Call Button
                ElevatedButton(
                  onPressed: () {
                    if (_selectedOutcome == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Choose a call outcome.')),
                      );
                      return;
                    }
                    if (_selectedOutcome == 'Call back later' &&
                        _followUpTime == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Choose a follow-up date and time.')),
                      );
                      return;
                    }
                    state.saveCall(
                      doctor,
                      _selectedOutcome!,
                      _notesCtrl.text,
                      _checkedPoints,
                      _selectedOutcome == 'Call back later'
                          ? _followUpTime
                          : null,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Call saved.')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save simulated call'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
