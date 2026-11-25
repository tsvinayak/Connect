import 'package:flutter/material.dart';
import '../../models/doctor.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class PriorityActionsWidget extends StatelessWidget {
  final Doctor doctor;
  final AppState state;
  final VoidCallback onAddTask;

  const PriorityActionsWidget({
    super.key,
    required this.doctor,
    required this.state,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    final openTasks =
        state.tasks.where((t) => t.doctorId == doctor.id && !t.done).toList();
    final hasPriority = doctor.next.isNotEmpty && doctor.next != 'None';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
                  Icon(Icons.bolt, size: 18, color: Color(0xFFD97706)),
                  SizedBox(width: 6),
                  Text(
                    'Priority Action',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              if (!doctor.dnc)
                TextButton.icon(
                  onPressed: onAddTask,
                  icon: const Icon(Icons.add_task, size: 14),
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
          const SizedBox(height: 10),

          // Primary Next Step
          if (hasPriority)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FBFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2EBE6)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F4F0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.arrow_forward,
                        size: 16, color: AppTheme.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.next,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Schedule: ${doctor.due}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Open Tasks Preview
          if (openTasks.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...openTasks.take(2).map((t) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.circle_outlined,
                            size: 18, color: AppTheme.primary),
                        onPressed: () => state.completeTask(t.id),
                        tooltip: 'Mark done',
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t.text,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: t.due.toLowerCase().contains('overdue')
                              ? AppTheme.tagRedBg
                              : AppTheme.tagGrayBg,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          t.due,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: t.due.toLowerCase().contains('overdue')
                                ? AppTheme.tagRedText
                                : AppTheme.tagGrayText,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],

          if (!hasPriority && openTasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No urgent follow-ups pending for this candidate.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}
