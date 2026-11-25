import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class ActivityTimelineWidget extends StatelessWidget {
  final Doctor doctor;
  final AppState state;

  const ActivityTimelineWidget({
    super.key,
    required this.doctor,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final notes = state.notes.where((n) => n.doctorId == doctor.id).toList();
    final calls = state.calls.where((c) => c.doctorId == doctor.id).toList();

    final timelineItems = <_TimelineItem>[];

    for (final c in calls) {
      timelineItems.add(_TimelineItem(
        id: c.id,
        isCall: true,
        title: 'Call: ${c.outcome}',
        dateDisplay: '${c.date.toLocal().toString().split('.').first} IST',
        detail:
            'Covered ${c.checkedPoints}/${c.totalPoints} qualification points',
        timestamp: c.date,
      ));
    }

    for (final n in notes) {
      timelineItems.add(_TimelineItem(
        id: n.id,
        isCall: false,
        title: 'Recruiter Note',
        dateDisplay: n.date,
        detail: n.text,
        timestamp: DateTime.tryParse(n.date) ?? DateTime(2025, 1, 1),
      ));
    }

    // Sort descending by date
    timelineItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Activity History (${timelineItems.length})',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddNoteDialog(context),
              icon: const Icon(Icons.note_add_outlined, size: 14),
              label: const Text('Add Note', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                minimumSize: const Size(0, 36),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (timelineItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.history,
                      size: 24, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                const Text(
                  'No activity recorded yet',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Logged calls and notes will appear here in chronological order.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: List.generate(timelineItems.length, (index) {
                final item = timelineItems[index];
                final isLast = index == timelineItems.length - 1;

                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: item.isCall
                                ? const Color(0xFFE8F4F0)
                                : const Color(0xFFEFF6FF),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.isCall
                                ? Icons.phone_outlined
                                : Icons.edit_note,
                            size: 16,
                            color: item.isCall
                                ? AppTheme.primary
                                : const Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    item.dateDisplay,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.detail,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF475569),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!isLast)
                      const Divider(height: 20, color: Color(0xFFF1F5F9)),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }

  void _showAddNoteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _AddNoteDialog(
        doctor: doctor,
        onSave: (text) => state.addNote(doctor.id, text),
      ),
    );
  }
}

class _AddNoteDialog extends StatefulWidget {
  final Doctor doctor;
  final void Function(String text) onSave;

  const _AddNoteDialog({
    required this.doctor,
    required this.onSave,
  });

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Add Recruiter Note',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          hintText: 'Log doctor conversation, preferences or updates...',
          border: OutlineInputBorder(),
        ),
        maxLines: 4,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_controller.text.trim().isNotEmpty) {
              widget.onSave(_controller.text.trim());
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save Note'),
        ),
      ],
    );
  }
}

class _TimelineItem {
  final String id;
  final bool isCall;
  final String title;
  final String dateDisplay;
  final String detail;
  final DateTime timestamp;

  _TimelineItem({
    required this.id,
    required this.isCall,
    required this.title,
    required this.dateDisplay,
    required this.detail,
    required this.timestamp,
  });
}
