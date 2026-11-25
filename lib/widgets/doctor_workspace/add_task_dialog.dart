import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../theme/app_theme.dart';

class AddTaskDialog extends StatefulWidget {
  final Doctor doctor;
  final void Function(String title, DateTime dueAt) onSave;

  const AddTaskDialog({
    super.key,
    required this.doctor,
    required this.onSave,
  });

  static Future<void> show({
    required BuildContext context,
    required Doctor doctor,
    required void Function(String title, DateTime dueAt) onSave,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AddTaskDialog(
        doctor: doctor,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  late final TextEditingController _titleController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String _activePreset = 'Tomorrow';

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day + 1);
    _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _applyPreset(String preset) {
    final now = DateTime.now();
    setState(() {
      _activePreset = preset;
      switch (preset) {
        case 'Today':
          _selectedDate = DateTime(now.year, now.month, now.day);
          _selectedTime = const TimeOfDay(hour: 17, minute: 0);
          break;
        case 'Tomorrow':
          _selectedDate = DateTime(now.year, now.month, now.day + 1);
          _selectedTime = const TimeOfDay(hour: 10, minute: 0);
          break;
        case 'Call Back':
          _selectedDate = DateTime(now.year, now.month, now.day);
          _selectedTime = const TimeOfDay(hour: 17, minute: 0);
          if (_titleController.text.trim().isEmpty ||
              _titleController.text.startsWith('Follow up') ||
              _titleController.text.startsWith('Call back')) {
            _titleController.text = 'Call back Dr. ${widget.doctor.name}';
          }
          break;
        case 'Follow up':
          _selectedDate = DateTime(now.year, now.month, now.day + 1);
          _selectedTime = const TimeOfDay(hour: 10, minute: 0);
          if (_titleController.text.trim().isEmpty ||
              _titleController.text.startsWith('Follow up') ||
              _titleController.text.startsWith('Call back')) {
            _titleController.text = 'Follow up with Dr. ${widget.doctor.name}';
          }
          break;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _activePreset = 'Custom';
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        _activePreset = 'Custom';
      });
    }
  }

  void _handleSave() {
    final text = _titleController.text.trim();
    if (text.isEmpty) return;

    final dueAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    widget.onSave(text, dueAt);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
    final dateDisplay =
        '${_selectedDate.day} ${months[_selectedDate.month - 1]} ${_selectedDate.year}';
    final timeDisplay = _selectedTime.format(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: [
          const Icon(Icons.add_task, color: AppTheme.primary, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Add Task for ${widget.doctor.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Title Input
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Task Description',
                hintText: 'e.g. Call back regarding Kochi opening...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 14),

            // Due Date & Time Presets
            const Text(
              'DUE DATE PRESET',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children:
                  ['Today', 'Tomorrow', 'Call Back', 'Follow up'].map((p) {
                final selected = _activePreset == p;
                return ChoiceChip(
                  label: Text(p, style: const TextStyle(fontSize: 11)),
                  selected: selected,
                  selectedColor: const Color(0xFFDFF5EE),
                  labelStyle: TextStyle(
                    color: selected ? AppTheme.primary : AppTheme.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (_) => _applyPreset(p),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Date & Time Custom Pickers
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 14),
                    label:
                        Text(dateDisplay, style: const TextStyle(fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textPrimary,
                      side: const BorderSide(color: AppTheme.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time, size: 14),
                    label:
                        Text(timeDisplay, style: const TextStyle(fontSize: 11)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textPrimary,
                      side: const BorderSide(color: AppTheme.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Save Task'),
        ),
      ],
    );
  }
}
