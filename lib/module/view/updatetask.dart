import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:taskmanager/core/constant/constants.dart';
import 'package:taskmanager/module/controller/task_controller.dart';
import 'package:taskmanager/module/model/task_model.dart';

class EditTaskScreen extends StatefulWidget {
  const EditTaskScreen({super.key});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final TaskController controller = Get.find<TaskController>();
  late final TaskModel task;

  @override
  void initState() {
    super.initState();
    task = Get.arguments as TaskModel;
    controller.populateFormForEdit(task);
  }

  @override
  Widget build(BuildContext context) {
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
          'Edit Task',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: TextButton.icon(
              onPressed: () => controller.updateTask(task),
              icon: const Icon(Icons.check_rounded, size: 20),
              label: const Text(
                'Update',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.accentBlue,
              ),
            ),
          ),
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
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              widgetSectionLabel('Title'),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: controller.titleController,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                decoration: _inputDecoration(
                  hintText: 'Enter task title',
                  prefixIcon: Icons.title_rounded,
                ),
                maxLength: 100,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
                textInputAction: TextInputAction.next,
              ),

              const SizedBox(height: AppSpacing.lg),

              widgetSectionLabel('Description'),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: controller.descriptionController,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                ),
                decoration: _inputDecoration(
                  hintText: 'Enter task description (optional)',
                  prefixIcon: Icons.notes_rounded,
                ),
                maxLines: 4,
                textInputAction: TextInputAction.newline,
              ),

              const SizedBox(height: AppSpacing.lg),

              widgetSectionLabel('Priority'),
              const SizedBox(height: AppSpacing.sm),
              Obx(
                () => Row(
                  children: ['Low', 'Medium', 'High'].map((priority) {
                    final isSelected =
                        controller.selectedPriority.value == priority;
                    final color = AppColors.getPriorityColor(priority);

                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: priority != 'High' ? AppSpacing.sm : 0,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () =>
                                controller.selectedPriority.value = priority,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? color.withOpacity(0.15)
                                    : AppColors.cardBg,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: isSelected
                                      ? color.withOpacity(0.5)
                                      : AppColors.surfaceBorder.withOpacity(
                                          0.5,
                                        ),
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.flag_rounded,
                                    size: 20,
                                    color: isSelected
                                        ? color
                                        : AppColors.textMuted,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    priority,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: isSelected
                                          ? color
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              widgetSectionLabel('Due Date'),
              const SizedBox(height: AppSpacing.sm),
              Obx(() {
                final dueDate = controller.selectedDueDate.value;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _pickDueDate(context),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: AppColors.surfaceBorder.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 20,
                            color: dueDate != null
                                ? AppColors.accentBlue
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              dueDate != null
                                  ? DateFormat(
                                      'EEEE, MMM dd, yyyy',
                                    ).format(dueDate)
                                  : 'Select due date (optional)',
                              style: TextStyle(
                                color: dueDate != null
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (dueDate != null)
                            IconButton(
                              onPressed: () =>
                                  controller.selectedDueDate.value = null,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: AppSpacing.lg),

              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.cardBg.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.surfaceBorder.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Created ${DateFormat('MMM dd, yyyy').format(task.createdDate)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget widgetSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: AppColors.textMuted.withOpacity(0.5),
        fontSize: 15,
      ),
      prefixIcon: Icon(prefixIcon, color: AppColors.textMuted, size: 20),
      filled: true,
      fillColor: AppColors.cardBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: AppColors.surfaceBorder.withOpacity(0.5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: AppColors.surfaceBorder.withOpacity(0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.accentRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.accentRed, width: 1.5),
      ),
      errorStyle: const TextStyle(color: AppColors.accentRed),
      counterStyle: const TextStyle(color: AppColors.textMuted),
    );
  }

  Future<void> _pickDueDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDueDate.value ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accentBlue,
              surface: AppColors.cardBg,
              onSurface: AppColors.textPrimary,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.selectedDueDate.value = picked;
    }
  }
}
