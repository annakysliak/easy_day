import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/task_item.dart';
import '../core/providers/task_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/confirm_delete_dialog.dart';
import '../core/widgets/edit_task_dialog.dart';

class DayTasksScreen extends StatefulWidget {
  final DateTime date;

  DayTasksScreen({
    super.key,
    DateTime? date,
  }) : date = date ?? DateTime(2026, 9, 30);

  @override
  State<DayTasksScreen> createState() => _DayTasksScreenState();
}

class _DayTasksScreenState extends State<DayTasksScreen> {
  String? _deletingTaskId;

  void _openEditDialog(TaskItem task) {
    showDialog(
      context: context,
      builder: (ctx) => EditTaskDialog(
        dateTitle: TaskItem.formatFullDate(widget.date),
        task: task,
        onSave: (updatedTask) {
          context.read<TaskProvider>().updateTask(updatedTask);
        },
      ),
    );
  }

  void _openDeleteConfirm(String taskId) {
    setState(() {
      _deletingTaskId = taskId;
    });

    showDialog(
      context: context,
      builder: (ctx) => ConfirmDeleteDialog(
        onConfirm: () {
          Navigator.pop(ctx);
          context.read<TaskProvider>().deleteTask(taskId);
          setState(() {
            _deletingTaskId = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Справу успішно видалено')),
          );
        },
        onCancel: () {
          Navigator.pop(ctx);
          setState(() {
            _deletingTaskId = null;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final tasks = taskProvider.getActiveTasksForDate(widget.date);

    return Scaffold(
      backgroundColor: AppColors.lilacScreenBg,
      body: SafeArea(
        child: Column(
          children: [
            // Верхній бар зі стрілкою назад і датою
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.textDark, size: 26),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        TaskItem.formatFullDate(widget.date),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Список справ на обраний день
            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                child: Text(
                  'Справ немає',
                  style:
                  TextStyle(color: AppColors.textDark, fontSize: 15),
                ),
              )
                  : ListView.separated(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 8),
                itemCount: tasks.length,
                separatorBuilder: (context, index) =>
                const SizedBox(height: 24),
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  final isDeleting = _deletingTaskId == task.id;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                if (task.time != null) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      const Icon(Icons.alarm,
                                          size: 18,
                                          color: AppColors.textDark),
                                      const SizedBox(width: 6),
                                      Text(
                                        task.time!,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              // Чекбокс виконання (переносить у «Виконані справи»)
                              GestureDetector(
                                onTap: () {
                                  context
                                      .read<TaskProvider>()
                                      .toggleTaskCompleted(task.id);
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Справу позначено як виконану!'),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.textDark,
                                        width: 2),
                                    borderRadius:
                                    BorderRadius.circular(3),
                                    color: task.isCompleted
                                        ? AppColors.textDark
                                        : Colors.transparent,
                                  ),
                                  child: task.isCompleted
                                      ? const Icon(Icons.check,
                                      size: 16, color: Colors.white)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Кнопка редагування
                              GestureDetector(
                                onTap: () => _openEditDialog(task),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: AppColors.lilacMedium,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.edit,
                                      size: 16,
                                      color: AppColors.textDark),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Кнопка видалення
                              GestureDetector(
                                onTap: () => _openDeleteConfirm(task.id),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: isDeleting
                                        ? AppColors.lilacMedium
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.delete_outline,
                                      size: 22,
                                      color: AppColors.textDark),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${task.priority} пріоритет',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        task.isOverdue
                            ? 'Справа протермінована!'
                            : 'Повідомимо за ${task.notifyBefore}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: task.isOverdue
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: task.isOverdue
                              ? AppColors.errorRed
                              : AppColors.textDark,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}