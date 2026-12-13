import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_item.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import 'custom_button.dart';

class EditTaskDialog extends StatefulWidget {
  final String dateTitle;
  final TaskItem task;
  final Function(TaskItem updatedTask) onSave;

  const EditTaskDialog({
    super.key,
    required this.dateTitle,
    required this.task,
    required this.onSave,
  });

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late TextEditingController _titleController;
  late bool _timeEnabled;
  late TimeOfDay _selectedTime;
  late String _priority;
  late String _notifyBefore;
  late bool _isCompleted;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _timeEnabled = widget.task.time != null;
    if (widget.task.time != null && widget.task.time!.contains(':')) {
      final parts = widget.task.time!.split(':');
      _selectedTime = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 20,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    } else {
      _selectedTime = const TimeOfDay(hour: 20, minute: 0);
    }
    _priority = widget.task.priority;
    _notifyBefore = widget.task.notifyBefore;
    _isCompleted = widget.task.isCompleted;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    if (!_timeEnabled) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  String get _formattedTime {
    final hh = _selectedTime.hour.toString().padLeft(2, '0');
    final mm = _selectedTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final hh = _selectedTime.hour.toString().padLeft(2, '0');
    final mm = _selectedTime.minute.toString().padLeft(2, '0');

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFBCA6F6),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  const Text(
                    'Редагування справи',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(4),
                      child: const Icon(Icons.close,
                          size: 18, color: AppColors.textDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.dateTitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 95,
                decoration: BoxDecoration(
                  color: const Color(0xFFEBE3EB),
                  border: Border(
                    bottom: BorderSide(
                      color: _validationError != null
                          ? const Color(0xFFBA1A1A)
                          : AppColors.inputBorderBottom,
                      width: 1.5,
                    ),
                  ),
                ),
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: TextField(
                  controller: _titleController,
                  maxLines: null,
                  onChanged: (_) {
                    if (_validationError != null) {
                      setState(() => _validationError = null);
                    }
                  },
                  style:
                  const TextStyle(fontSize: 14, color: AppColors.textDark),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (_validationError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _validationError!,
                  style: const TextStyle(
                    color: Color(0xFFBA1A1A),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Час виконання',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark),
                  ),
                  const SizedBox(width: 8),
                  Checkbox(
                    value: _timeEnabled,
                    activeColor: AppColors.textDark,
                    onChanged: (val) {
                      setState(() => _timeEnabled = val ?? false);
                    },
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _timeEnabled ? Colors.white : Colors.white54,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.black26),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(hh,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          const Text(' : '),
                          Text(mm,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    flex: 3,
                    child: Text(
                      'Пріоритет справи',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCAFF7),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _priority,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white),
                          items: ['Високий', 'Середній', 'Низький'].map((e) {
                            return DropdownMenuItem(
                                value: e,
                                child: Text(e,
                                    style: const TextStyle(fontSize: 13)));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _priority = val);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    flex: 3,
                    child: Text(
                      'Повідомити за',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCAFF7),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _notifyBefore,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white),
                          items:
                          ['12 годин', '1 година', '30 хвилин'].map((e) {
                            return DropdownMenuItem(
                                value: e,
                                child: Text(e,
                                    style: const TextStyle(fontSize: 13)));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _notifyBefore = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Статус: Виконана',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const Spacer(),
                  Checkbox(
                    value: _isCompleted,
                    activeColor: AppColors.textDark,
                    onChanged: (val) {
                      setState(() => _isCompleted = val ?? false);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              taskProvider.isUpdating
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                text: 'Зберегти зміни',
                onPressed: () {
                  final newTitle = _titleController.text.trim();
                  if (newTitle.isEmpty) {
                    setState(() {
                      _validationError = 'Назва справи не може бути порожньою';
                    });
                    return;
                  }

                  final messenger = ScaffoldMessenger.of(context);
                  widget.onSave(
                    widget.task.copyWith(
                      title: newTitle,
                      time: _timeEnabled ? _formattedTime : null,
                      clearTime: !_timeEnabled,
                      priority: _priority,
                      notifyBefore: _notifyBefore,
                      isCompleted: _isCompleted,
                      completedAt: _isCompleted
                          ? (widget.task.completedAt ?? DateTime.now())
                          : null,
                      clearCompletedAt: !_isCompleted,
                    ),
                  );
                  Navigator.pop(context);
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Зміни успішно збережено'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}