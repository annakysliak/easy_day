import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/task_item.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/task_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/add_task_dialog.dart';
import 'day_tasks_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final List<DateTime> _days = [
    DateTime(2026, 9, 29),
    DateTime(2026, 9, 30),
    DateTime(2026, 10, 1),
    DateTime(2026, 10, 2),
    DateTime(2026, 10, 3),
    DateTime(2026, 10, 4),
    DateTime(2026, 10, 5),
    DateTime(2026, 10, 6),
  ];

  int? _selectedRowIndex;
  bool _showSuccessToast = false;

  void _openAddTask(DateTime date) {
    final defaultPriority = context.read<AuthProvider>().defaultPriority;

    showDialog(
      context: context,
      builder: (ctx) => AddTaskDialog(
        dateTitle: TaskItem.formatFullDate(date),
        initialPriority: defaultPriority,
        onTaskAdded: (title, time, priority, notifyBefore) async {
          await context.read<TaskProvider>().addTask(
            title: title,
            date: date,
            time: time,
            priority: priority,
            notifyBefore: notifyBefore,
          );

          if (!mounted) return;
          setState(() {
            _showSuccessToast = true;
          });

          Future.delayed(const Duration(milliseconds: 2500), () {
            if (mounted) {
              setState(() => _showSuccessToast = false);
            }
          });
        },
      ),
    );
  }

  void _onRowTapped(int index) {
    if (_selectedRowIndex == index) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DayTasksScreen(date: _days[index]),
        ),
      );
    } else {
      setState(() {
        _selectedRowIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Список справ',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _days.length,
            itemBuilder: (context, index) {
              final date = _days[index];
              final isSelected = _selectedRowIndex == index;
              final taskCount = taskProvider.getActiveCountForDate(date);
              final weekday = TaskItem.weekdayShort(date);
              final dayMonth = '${date.day}\n${TaskItem.monthShort(date.month)}';

              return GestureDetector(
                onTap: () => _onRowTapped(index),
                child: Container(
                  color: isSelected ? AppColors.lilacDark : Colors.transparent,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.lilacMedium
                              : AppColors.lilacLight,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$weekday\n$dayMonth',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            height: 1.1,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Text(
                          taskCount == 0 ? 'Справ немає' : 'Справ: $taskCount',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (taskCount > 0
                                ? AppColors.textDark
                                : AppColors.textMuted),
                            fontWeight: isSelected || taskCount > 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.add,
                          size: 28,
                          color: isSelected ? Colors.white : AppColors.textDark,
                        ),
                        onPressed: () => _openAddTask(date),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_showSuccessToast)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBE3EB),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Справу успішно додано!',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.chat_bubble_outline,
                        size: 16, color: AppColors.textDark),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}