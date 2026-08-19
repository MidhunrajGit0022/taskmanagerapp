import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskmanager/core/constant/constants.dart';
import 'package:taskmanager/core/utils/textfield_decoration.dart';
import 'package:taskmanager/module/controller/task_controller.dart';
import 'package:taskmanager/module/view/widgets/empty_state.dart';
import 'package:taskmanager/module/view/widgets/sync_indicator.dart';
import 'package:taskmanager/module/view/widgets/task_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with SingleTickerProviderStateMixin {
  final TaskController controller = Get.find<TaskController>();
  final TextEditingController _searchController = TextEditingController();
  late final AnimationController _fabAnimController;

  @override
  void initState() {
    super.initState();
    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: widgetAppBar(),
      floatingActionButton: ScaleTransition(
        scale: CurvedAnimation(
          parent: _fabAnimController,
          curve: Curves.easeOutBack,
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            controller.titleController.clear();
            controller.descriptionController.clear();
            controller.selectedPriority.value = 'Medium';
            controller.selectedDueDate.value = null;
            Get.toNamed('/add');
          },
          backgroundColor: AppColors.accentBlue,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'New Task',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          elevation: 4,
        ),
      ),
      body: Column(
        children: [
          widgetSearchBar(),

          widgetFilterSortRow(),

          widgetTaskCount(),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return widgetLoadingState();
              }

              if (controller.hasError.value) {
                return ErrorStateWidget(
                  message: controller.errorMessage.value,
                  onRetry: () => controller.loadTasks(),
                );
              }

              final tasks = controller.filteredTasks;

              if (tasks.isEmpty) {
                if (controller.searchQuery.value.isNotEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.search_off_rounded,
                    title: 'No results found',
                    subtitle: 'Try a different search term',
                  );
                }
                if (controller.filterMode.value == FilterMode.completed) {
                  return const EmptyStateWidget(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'No completed tasks',
                    subtitle: 'Complete some tasks to see them here',
                  );
                }
                if (controller.filterMode.value == FilterMode.pending) {
                  return const EmptyStateWidget(
                    icon: Icons.pending_actions_rounded,
                    title: 'No pending tasks',
                    subtitle: 'All tasks are completed!',
                  );
                }
                return const EmptyStateWidget();
              }

              return RefreshIndicator(
                onRefresh: () => controller.loadTasks(),
                color: AppColors.accentBlue,
                backgroundColor: AppColors.cardBg,
                child: ListView.builder(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.xs,
                    bottom: 100,
                  ),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      onTap: () => Get.toNamed('/details', arguments: task),
                      onToggleComplete: () => controller.toggleCompletion(task),
                      onDelete: () => controller.deleteTask(task),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget widgetAppBar() {
    return AppBar(
      backgroundColor: AppColors.cardBg,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Icon(Icons.task_alt_rounded, color: AppColors.accentBlue, size: 26),
          SizedBox(width: AppSpacing.sm),
          Text(
            'Task Manager',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      actions: const [
        SyncIndicator(),
        SizedBox(width: AppSpacing.sm),
      ],
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: AppColors.surfaceBorder.withOpacity(0.5),
        ),
      ),
    );
  }

  Widget widgetSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.surfaceBorder.withOpacity(0.5)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => controller.searchQuery.value = value,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
        decoration: TextFieldDecoration.commonTextfield(
          hintText: 'Search tasks...',
          hintStyle: TextStyle(
            color: AppColors.textMuted.withOpacity(0.6),
            fontSize: 15,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textMuted,
            size: 22,
          ),
          suffixIcon: Obx(
            () => controller.searchQuery.value.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      controller.searchQuery.value = '';
                    },
                  )
                : const SizedBox.shrink(),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: AppSpacing.md,
          ),
        ),
      ),
    );
  }

  Widget widgetFilterSortRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              () => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: FilterMode.values.map((mode) {
                    final isSelected = controller.filterMode.value == mode;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: FilterChip(
                        label: Text(_filterLabel(mode)),
                        selected: isSelected,
                        onSelected: (_) => controller.filterMode.value = mode,
                        backgroundColor: AppColors.cardBg,
                        selectedColor: AppColors.accentBlue.withOpacity(0.15),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.accentBlue
                              : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.accentBlue.withOpacity(0.4)
                              : AppColors.surfaceBorder.withOpacity(0.5),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 0,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          Obx(
            () => PopupMenuButton<SortMode>(
              icon: Icon(
                Icons.sort_rounded,
                color: controller.sortMode.value == SortMode.dueDate
                    ? AppColors.textSecondary
                    : AppColors.accentBlue,
                size: 22,
              ),
              tooltip: 'Sort by',
              color: AppColors.cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(
                  color: AppColors.surfaceBorder.withOpacity(0.5),
                ),
              ),
              onSelected: (mode) => controller.sortMode.value = mode,
              itemBuilder: (context) => [
                widgetSortItem(
                  SortMode.dueDate,
                  'Due Date',
                  Icons.calendar_today_rounded,
                ),
                widgetSortItem(
                  SortMode.priority,
                  'Priority',
                  Icons.flag_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<SortMode> widgetSortItem(
    SortMode mode,
    String label,
    IconData icon,
  ) {
    final isSelected = controller.sortMode.value == mode;
    return PopupMenuItem<SortMode>(
      value: mode,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: isSelected ? AppColors.accentBlue : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? AppColors.accentBlue : AppColors.textPrimary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            const Icon(
              Icons.check_rounded,
              size: 18,
              color: AppColors.accentBlue,
            ),
          ],
        ],
      ),
    );
  }

  Widget widgetTaskCount() {
    return Obx(() {
      final tasks = controller.filteredTasks;
      final total = controller.tasks.length;
      final completed = controller.tasks.where((t) => t.isCompleted).length;

      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + 4,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Text(
              '${tasks.length} task${tasks.length == 1 ? '' : 's'}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accentGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                '$completed/$total done',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.accentGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget widgetLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.surfaceBorder.withOpacity(0.3)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(width: 200, height: 16),
                const SizedBox(height: AppSpacing.sm),
                _shimmerBox(width: double.infinity, height: 12),
                const SizedBox(height: AppSpacing.sm),
                _shimmerBox(width: 120, height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _shimmerBox({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surfaceBorder.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  String _filterLabel(FilterMode mode) {
    switch (mode) {
      case FilterMode.all:
        return 'All';
      case FilterMode.completed:
        return 'Completed';
      case FilterMode.pending:
        return 'Pending';
    }
  }
}
