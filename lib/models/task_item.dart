class TaskItem {
  final String id;
  final String doctorId;
  final String text;
  final String due;
  final DateTime? dueAt;
  bool done;
  final bool followup;
  final String assignedTo;

  TaskItem({
    required this.id,
    required this.doctorId,
    required this.text,
    required this.due,
    this.dueAt,
    this.done = false,
    this.followup = false,
    this.assignedTo = 'You',
  });
}
