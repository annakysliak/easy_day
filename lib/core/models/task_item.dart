import 'package:cloud_firestore/cloud_firestore.dart';

class TaskItem {
  final String id;
  final String title;
  final DateTime date;
  final String? time; // Наприклад, '20:00' або null, якщо час вимкнено
  final String priority; // 'Високий', 'Середній', 'Низький'
  final String notifyBefore; // '12 годин', '1 година', '30 хвилин', 'Вимкнено'
  final bool isCompleted;
  final DateTime? completedAt;
  final bool isOverdue;

  const TaskItem({
    required this.id,
    required this.title,
    required this.date,
    this.time,
    this.priority = 'Високий',
    this.notifyBefore = '12 годин',
    this.isCompleted = false,
    this.completedAt,
    this.isOverdue = false,
  });

  int get priorityWeight {
    switch (priority) {
      case 'Високий':
        return 3;
      case 'Середній':
        return 2;
      case 'Низький':
        return 1;
      default:
        return 0;
    }
  }

  TaskItem copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? time,
    bool clearTime = false,
    String? priority,
    String? notifyBefore,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    bool? isOverdue,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: clearTime ? null : (time ?? this.time),
      priority: priority ?? this.priority,
      notifyBefore: notifyBefore ?? this.notifyBefore,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      isOverdue: isOverdue ?? this.isOverdue,
    );
  }

  // Серіалізація для Cloud Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'date': Timestamp.fromDate(date),
      'time': time,
      'priority': priority,
      'notifyBefore': notifyBefore,
      'isCompleted': isCompleted,
      'completedAt':
      completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'isOverdue': isOverdue,
    };
  }

  // Десеріалізація документа з Cloud Firestore
  factory TaskItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

  DateTime parsedDate = DateTime.now();
  final rawDate = data['date'];
  if (rawDate is Timestamp) {
  parsedDate = rawDate.toDate();
  } else if (rawDate is String) {
  parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
  }

  DateTime? parsedCompletedAt;
  final rawCompletedAt = data['completedAt'];
  if (rawCompletedAt is Timestamp) {
  parsedCompletedAt = rawCompletedAt.toDate();
  } else if (rawCompletedAt is String) {
  parsedCompletedAt = DateTime.tryParse(rawCompletedAt);
  }

  return TaskItem(
  id: doc.id,
  title: data['title'] as String? ?? '',
  date: parsedDate,
  time: data['time'] as String?,
  priority: data['priority'] as String? ?? 'Високий',
  notifyBefore: data['notifyBefore'] as String? ?? '12 годин',
  isCompleted: data['isCompleted'] as bool? ?? false,
  completedAt: parsedCompletedAt,
  isOverdue: data['isOverdue'] as bool? ?? false,
  );
  }

  // Серіалізація для локального сховища (SharedPreferences)
  Map<String, dynamic> toJson() {
  return {
  'id': id,
  'title': title,
  'date': date.toIso8601String(),
  'time': time,
  'priority': priority,
  'notifyBefore': notifyBefore,
  'isCompleted': isCompleted,
  'completedAt': completedAt?.toIso8601String(),
  'isOverdue': isOverdue,
  };
  }

  factory TaskItem.fromJson(Map<String, dynamic> json) {
  return TaskItem(
  id: json['id'] as String,
  title: json['title'] as String,
  date: DateTime.parse(json['date'] as String),
  time: json['time'] as String?,
  priority: json['priority'] as String? ?? 'Високий',
  notifyBefore: json['notifyBefore'] as String? ?? '12 годин',
  isCompleted: json['isCompleted'] as bool? ?? false,
  completedAt: json['completedAt'] != null
  ? DateTime.parse(json['completedAt'] as String)
      : null,
  isOverdue: json['isOverdue'] as bool? ?? false,
  );
  }

  // Форматування дати українською для екранів застосунку
  static String weekdayShort(DateTime d) {
  const days = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'нд'];
  return days[d.weekday - 1];
  }

  static String monthShort(int month) {
  const months = [
  'січ', 'лют', 'бер', 'квіт', 'трав', 'черв',
  'лип', 'серп', 'вер', 'жовт', 'лист', 'груд'
  ];
  return months[month - 1];
  }

  static String monthGenitive(int month) {
  const months = [
  'січня', 'лютого', 'березня', 'квітня', 'травня', 'червня',
  'липня', 'серпня', 'вересня', 'жовтня', 'листопада', 'грудня'
  ];
  return months[month - 1];
  }

  static String formatFullDate(DateTime d) {
  return '${d.day} ${monthGenitive(d.month)} ${d.year}';
  }

  String get dayMonthSlash {
  final dd = date.day.toString().padLeft(2, '0');
  final mm = date.month.toString().padLeft(2, '0');
  return '$dd/$mm';
  }

  String get formattedCompletedAt {
  final dt = completedAt ?? date;
  final hh = dt.hour.toString().padLeft(2, '0');
  final min = dt.minute.toString().padLeft(2, '0');
  return 'Завершено ${dt.day} ${monthGenitive(dt.month)} о $hh:$min';
  }
}