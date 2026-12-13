import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/task_item.dart';
import '../core/providers/task_provider.dart';
import '../core/theme/app_colors.dart';

class CompletedTasksScreen extends StatelessWidget {
  const CompletedTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final completedTasks = taskProvider.filteredCompletedTasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Виконані справи',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          PopupMenuButton<TaskSortType>(
            icon: const Icon(Icons.sort, color: AppColors.textDark),
            tooltip: 'Сортування',
            onSelected: (sort) => context.read<TaskProvider>().setSortType(sort),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: TaskSortType.dateDesc,
                child: Text('Спочатку новіші'),
              ),
              PopupMenuItem(
                value: TaskSortType.dateAsc,
                child: Text('Спочатку старіші'),
              ),
              PopupMenuItem(
                value: TaskSortType.priorityDesc,
                child: Text('За пріоритетом'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Панель пошуку та фільтрації за пріоритетом
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) =>
                      context.read<TaskProvider>().setSearchQuery(value),
                  decoration: InputDecoration(
                    hintText: 'Пошук виконаної справи...',
                    hintStyle: const TextStyle(
                        fontSize: 13, color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search,
                        size: 20, color: AppColors.textMuted),
                    filled: true,
                    fillColor: AppColors.inputBackground,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Усі', 'Високий', 'Середній', 'Низький']
                        .map((priority) {
                      final isSelected =
                          taskProvider.priorityFilter == priority;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            priority,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.lilacDark,
                          backgroundColor: AppColors.lilacLight,
                          onSelected: (_) => context
                              .read<TaskProvider>()
                              .setPriorityFilter(priority),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Список виконаних справ
          Expanded(
            child: completedTasks.isEmpty
                ? const Center(
              child: Text(
                'Список виконаних справ порожній',
                style:
                TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              itemCount: completedTasks.length,
              separatorBuilder: (context, index) =>
              const SizedBox(height: 18),
              itemBuilder: (context, index) {
                final task = completedTasks[index];
                final weekday = TaskItem.weekdayShort(task.date);
                final dayMonth =
                    '${task.date.day}\n${TaskItem.monthShort(task.date.month)}';

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.lilacLight,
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
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            task.formattedCompletedAt,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          if (task.isOverdue) ...[
                            const SizedBox(height: 2),
                            const Text(
                              'Справа була протермінована!',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.errorRed,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}