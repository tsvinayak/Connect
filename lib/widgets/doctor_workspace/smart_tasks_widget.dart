import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../models/task_item.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class SmartTasksWidget extends StatelessWidget {
  final Doctor doctor;
  final AppState state;
  final VoidCallback onAddTask;

  const SmartTasksWidget({
    super.key,
    required this.doctor,
    required this.state,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    final allTasks = state.tasks.where((t) => t.doctorId == doctor.id).toList();
    final pendingTasks = allTasks.where((t) => !t.done).toList();
    final completedTasks = allTasks.where((t) => t.done).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
              Row(
                children: [
                  const Text(
                    'Tasks & Follow-ups',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (pendingTasks.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${pendingTasks.length} open',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (!doctor.dnc)
                TextButton.icon(
                  onPressed: onAddTask,
                  icon: const Icon(Icons.add, size: 15),
                  label: const Text('Add task', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (allTasks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FBFA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'All clear! No tasks recorded for this candidate.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ),
            )
          else ...[
            // Pending Tasks
            ...pendingTasks.map((t) => _buildTaskItem(t, false)),

            // Completed Tasks (Collapsible or subtle section)
            if (completedTasks.isNotEmpty) ...[
              if (pendingTasks.isNotEmpty)
                const Divider(height: 18, color: Color(0xFFF0F4F2)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Completed (${completedTasks.length})',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
              ...completedTasks.map((t) => _buildTaskItem(t, true)),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildTaskItem(TaskItem task, bool isDone) {
    final isOverdue = !isDone && task.due.toLowerCase().contains('overdue');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Icon(
              isDone ? Icons.check_circle : Icons.circle_outlined,
              size: 20,
              color: isDone ? const Color(0xFF10B981) : AppTheme.primary,
            ),
            onPressed: isDone ? null : () => state.completeTask(task.id),
            tooltip: isDone ? 'Completed' : 'Mark complete',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.text,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                    color: isDone ? AppTheme.textMuted : AppTheme.textPrimary,
                  ),
                ),
                if (task.assignedTo.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Assigned to: ${task.assignedTo}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: isOverdue
                  ? AppTheme.tagRedBg
                  : isDone
                      ? const Color(0xFFF1F5F9)
                      : AppTheme.tagGrayBg,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              task.due,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isOverdue
                    ? AppTheme.tagRedText
                    : isDone
                        ? AppTheme.textMuted
                        : AppTheme.tagGrayText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
