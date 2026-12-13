import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/task_item.dart';
import '../core/providers/task_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/confirm_delete_dialog.dart';
import '../core/widgets/edit_task_dialog.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // Початково відкриваємо серпень 2026 (17 число) відповідно до макету ЛР №2
  DateTime _selectedDate = DateTime(2026, 8, 17);
  int _displayedYear = 2026;
  int _displayedMonth = 8;

  static const List<String> _monthShortEn = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  void _changeMonth(int delta) {
    setState(() {
      final next = DateTime(_displayedYear, _displayedMonth + delta, 1);
      _displayedYear = next.year;
      _displayedMonth = next.month;
      _selectedDate = DateTime(_displayedYear, _displayedMonth, 1);
    });
  }

  void _changeYear(int delta) {
    setState(() {
      _displayedYear += delta;
      _selectedDate = DateTime(_displayedYear, _displayedMonth, 1);
    });
  }

  List<DateTime> _generateCalendarDays(int year, int month) {
    final firstDayOfMonth = DateTime(year, month, 1);
    // У макеті тиждень починається з неділі (S M T W T F S)
    final startOffset = firstDayOfMonth.weekday % 7;
    final startDate = firstDayOfMonth.subtract(Duration(days: startOffset));
    return List.generate(42, (index) => startDate.add(Duration(days: index)));
  }

  void _openEditDialog(TaskItem task) {
    showDialog(
      context: context,
      builder: (ctx) => EditTaskDialog(
        dateTitle: TaskItem.formatFullDate(task.date),
        task: task,
        onSave: (updatedTask) {
          context.read<TaskProvider>().updateTask(updatedTask);
        },
      ),
    );
  }

  void _openDeleteConfirm(String taskId) {
    showDialog(
      context: context,
      builder: (ctx) => ConfirmDeleteDialog(
        onConfirm: () {
          Navigator.pop(ctx);
          context.read<TaskProvider>().deleteTask(taskId);
        },
        onCancel: () => Navigator.pop(ctx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final daysGrid = _generateCalendarDays(_displayedYear, _displayedMonth);
    final monthTotal =
    taskProvider.getTasksCountForMonth(_displayedYear, _displayedMonth);
    final selectedDayTasks = taskProvider.getTasksForDate(_selectedDate);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Календар',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Календарна плашка
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F3FB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _changeMonth(-1),
                            child: const Icon(Icons.chevron_left,
                                size: 20, color: AppColors.textDark),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _monthShortEn[_displayedMonth - 1],
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          const Icon(Icons.arrow_drop_down, size: 18),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => _changeMonth(1),
                            child: const Icon(Icons.chevron_right,
                                size: 20, color: AppColors.textDark),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => _changeYear(-1),
                            child: const Icon(Icons.chevron_left,
                                size: 20, color: AppColors.textDark),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_displayedYear',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          const Icon(Icons.arrow_drop_down, size: 18),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () => _changeYear(1),
                            child: const Icon(Icons.chevron_right,
                                size: 20, color: AppColors.textDark),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('S',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                      Text('M',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                      Text('T',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                      Text('W',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                      Text('T',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                      Text('F',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                      Text('S',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 6 тижнів календаря
                  ...List.generate(6, (weekIndex) {
                    final weekDays =
                    daysGrid.sublist(weekIndex * 7, (weekIndex + 1) * 7);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: weekDays.map((day) {
                          final isCurrentMonth = day.month == _displayedMonth;
                          final isSelected = day.year == _selectedDate.year &&
                              day.month == _selectedDate.month &&
                              day.day == _selectedDate.day;
                          final count = isCurrentMonth
                              ? taskProvider.getTasksForDate(day).length
                              : 0;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDate = day;
                                _displayedYear = day.year;
                                _displayedMonth = day.month;
                              });
                            },
                            child: SizedBox(
                              width: 32,
                              height: 32,
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  if (isSelected)
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF6B58A6),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  Text(
                                    '${day.day}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: isSelected
                                          ? Colors.white
                                          : (isCurrentMonth
                                          ? AppColors.textDark
                                          : Colors.black26),
                                    ),
                                  ),
                                  if (count > 0)
                                    Positioned(
                                      top: -4,
                                      right: -2,
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFCAB6F8),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '$count',
                                          style: const TextStyle(
                                            fontSize: 8,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Center(
              child: Text(
                'Загальна кількість справ місяця: $monthTotal',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Список карток справ для вибраної дати
            if (selectedDayTasks.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'На обрану дату справ немає',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ),
              )
            else
              ...selectedDayTasks.map((task) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFE9F7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.apps,
                            size: 20, color: Color(0xFF8F889B)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.dayMonthSlash,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: AppColors.textDark,
                                ),
                              ),
                              if (task.time != null) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.alarm,
                                        size: 16, color: AppColors.textDark),
                                    const SizedBox(width: 4),
                                    Text(task.time!,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text('${task.priority} пріоритет',
                                  style: const TextStyle(fontSize: 12)),
                              Text('Повідомимо за ${task.notifyBefore}',
                                  style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => context
                                  .read<TaskProvider>()
                                  .toggleTaskCompleted(task.id),
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: AppColors.textDark, width: 1.8),
                                  borderRadius: BorderRadius.circular(3),
                                  color: task.isCompleted
                                      ? AppColors.textDark
                                      : Colors.transparent,
                                ),
                                child: task.isCompleted
                                    ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => _openEditDialog(task),
                              child: const Icon(Icons.edit,
                                  size: 18, color: AppColors.textDark),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => _openDeleteConfirm(task.id),
                              child: const Icon(Icons.delete_outline,
                                  size: 20, color: AppColors.textDark),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}