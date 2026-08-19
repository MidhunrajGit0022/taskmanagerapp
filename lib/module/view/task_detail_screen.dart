import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:taskmanager/core/constant/constants.dart';
import 'package:taskmanager/module/controller/task_controller.dart';
import 'package:taskmanager/module/model/task_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskController controller = Get.find<TaskController>();
    final TaskModel task = Get.arguments as TaskModel;

    final priorityColor = AppColors.getPriorityColor(task.priority);
    final bool isOverdue =
        task.dueDate != null &&
        !task.isCompleted &&
        task.dueDate!.isBefore(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.cardBg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Task Details',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed('/edit', arguments: task),
            icon: const Icon(Icons.edit_rounded, size: 22),
            color: AppColors.accentBlue,
            tooltip: 'Edit Task',
          ),
          IconButton(
            onPressed: () => _confirmDelete(context, controller, task),
            icon: const Icon(Icons.delete_outline_rounded, size: 22),
            color: AppColors.accentRed,
            tooltip: 'Delete Task',
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.surfaceBorder.withOpacity(0.5),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: task.isCompleted
                        ? AppColors.completed.withOpacity(0.12)
                        : AppColors.pending.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: task.isCompleted
                          ? AppColors.completed.withOpacity(0.3)
                          : AppColors.pending.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        task.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: task.isCompleted
                            ? AppColors.completed
                            : AppColors.pending,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        task.isCompleted ? 'Completed' : 'Pending',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: task.isCompleted
                              ? AppColors.completed
                              : AppColors.pending,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: priorityColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.flag_rounded, size: 16, color: priorityColor),
                      const SizedBox(width: 6),
                      Text(
                        '${task.priority} Priority',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: priorityColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),

                if (!task.isSynced)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.unsynced.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          size: 14,
                          color: AppColors.unsynced,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Not synced',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.unsynced,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            Text(
              task.title,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: task.isCompleted
                    ? AppColors.textMuted
                    : AppColors.textPrimary,
                decoration: task.isCompleted
                    ? TextDecoration.lineThrough
                    : null,
                decorationColor: AppColors.textMuted,
                height: 1.3,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            if (task.description.isNotEmpty) ...[
              widgetDetailCard(
                icon: Icons.notes_rounded,
                label: 'Description',
                child: Text(
                  task.description,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            if (task.dueDate != null) ...[
              widgetDetailCard(
                icon: Icons.schedule_rounded,
                label: 'Due Date',
                iconColor: isOverdue ? AppColors.overdue : AppColors.accentBlue,
                child: Row(
                  children: [
                    Text(
                      DateFormat('EEEE, MMMM dd, yyyy').format(task.dueDate!),
                      style: TextStyle(
                        fontSize: 15,
                        color: isOverdue
                            ? AppColors.overdue
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isOverdue) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.overdue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Text(
                          'OVERDUE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.overdue,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            widgetDetailCard(
              icon: Icons.calendar_today_rounded,
              label: 'Created',
              child: Text(
                DateFormat(
                  'EEEE, MMMM dd, yyyy – hh:mm a',
                ).format(task.createdDate),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  controller.toggleCompletion(task);
                  Get.back();
                },
                icon: Icon(
                  task.isCompleted
                      ? Icons.undo_rounded
                      : Icons.check_circle_rounded,
                  size: 22,
                ),
                label: Text(
                  task.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: task.isCompleted
                      ? AppColors.pending.withOpacity(0.15)
                      : AppColors.completed.withOpacity(0.15),
                  foregroundColor: task.isCompleted
                      ? AppColors.pending
                      : AppColors.completed,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    side: BorderSide(
                      color: task.isCompleted
                          ? AppColors.pending.withOpacity(0.3)
                          : AppColors.completed.withOpacity(0.3),
                    ),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget widgetDetailCard({
    required IconData icon,
    required String label,
    required Widget child,
    Color? iconColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.surfaceBorder.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor ?? AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    TaskController controller,
    TaskModel task,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        title: const Text(
          'Delete Task',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this task? This action cannot be undone.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.deleteTask(task);
              Get.back();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.accentRed),
            ),
          ),
        ],
      ),
    );
  }
}
