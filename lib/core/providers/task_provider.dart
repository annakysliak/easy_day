import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/task_item.dart';
import '../repositories/tasks_repository.dart';
import '../services/local_storage_service.dart';

enum TaskSortType { dateDesc, dateAsc, priorityDesc }

// Стани процесів створення та редагування записів (Завдання 7)
enum TaskOperationStatus { idle, creating, updating, success, error }

class TaskProvider extends ChangeNotifier {
  final TasksRepository _tasksRepository;
  final LocalStorageService _storage;
  final FirebaseAuth _auth;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<TaskItem>>? _tasksSubscription;

  TaskProvider({
    TasksRepository? tasksRepository,
    LocalStorageService? storageService,
    FirebaseAuth? firebaseAuth,
  })  : _tasksRepository = tasksRepository ?? FirestoreTasksRepository(),
        _storage = storageService ?? LocalStorageService(),
        _auth = firebaseAuth ?? FirebaseAuth.instance {
    _authSubscription = _auth.authStateChanges().listen((user) {
      if (user != null) {
        _subscribeToUserTasks(user.uid);
      } else {
        _tasksSubscription?.cancel();
        _tasks = [];
        notifyListeners();
      }
    });
  }

  List<TaskItem> _tasks = [];
  bool _isLoading = false;
  TaskOperationStatus _operationStatus = TaskOperationStatus.idle;
  String? _errorMessage;

  // Параметри фільтрації та сортування
  String _priorityFilter = 'Усі'; // 'Усі', 'Високий', 'Середній', 'Низький'
  String _searchQuery = '';
  TaskSortType _sortType = TaskSortType.dateDesc;

  bool get isLoading => _isLoading;
  TaskOperationStatus get operationStatus => _operationStatus;
  bool get isCreating => _operationStatus == TaskOperationStatus.creating;
  bool get isUpdating => _operationStatus == TaskOperationStatus.updating;
  String? get errorMessage => _errorMessage;

  String get priorityFilter => _priorityFilter;
  String get searchQuery => _searchQuery;
  TaskSortType get sortType => _sortType;
  List<TaskItem> get allTasks => List.unmodifiable(_tasks);

  String? get _currentUid => _auth.currentUser?.uid;

  void resetOperationState() {
    _operationStatus = TaskOperationStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void _subscribeToUserTasks(String uid) {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _tasksSubscription?.cancel();
    _tasksSubscription = _tasksRepository.watchTasks(uid).listen(
          (cloudTasks) async {
        _tasks = cloudTasks;
        _isLoading = false;
        _errorMessage = null;
        await _storage.saveTasks(_tasks);
        notifyListeners();
      },
      onError: (error) async {
        _errorMessage = 'Помилка синхронізації: $error';
        final cached = await _storage.loadTasks();
        if (cached != null) {
          _tasks = cached;
        }
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // Завантаження спискових даних із Cloud Firestore через репозиторій
  Future<void> loadTasks() async {
    final uid = _currentUid;
    if (uid == null) {
      final cached = await _storage.loadTasks();
      _tasks = cached ?? [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cloudTasks = await _tasksRepository.getTasks(uid);
      _tasks = cloudTasks;
      await _storage.saveTasks(_tasks);
    } catch (e) {
      _errorMessage = 'Не вдалося завантажити справи з хмари: $e';
      final cached = await _storage.loadTasks();
      if (cached != null) {
        _tasks = cached;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setPriorityFilter(String priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setSortType(TaskSortType sortType) {
    _sortType = sortType;
    notifyListeners();
  }

  // Відфільтровані та відсортовані виконані справи (вимога 4.1.9)
  List<TaskItem> get filteredCompletedTasks {
    var list = _tasks.where((t) => t.isCompleted).toList();

    if (_priorityFilter != 'Усі') {
      list = list.where((t) => t.priority == _priorityFilter).toList();
    }
    if (_searchQuery.isNotEmpty) {
      list = list
          .where((t) => t.title.toLowerCase().contains(_searchQuery))
          .toList();
    }

    list.sort((a, b) {
      switch (_sortType) {
        case TaskSortType.dateDesc:
          final da = a.completedAt ?? a.date;
          final db = b.completedAt ?? b.date;
          return db.compareTo(da);
        case TaskSortType.dateAsc:
          final da = a.completedAt ?? a.date;
          final db = b.completedAt ?? b.date;
          return da.compareTo(db);
        case TaskSortType.priorityDesc:
          return b.priorityWeight.compareTo(a.priorityWeight);
      }
    });

    return list;
  }

  // Активні (невиконані) справи для конкретного дня
  List<TaskItem> getActiveTasksForDate(DateTime date) {
    var list = _tasks
        .where((t) => !t.isCompleted && _isSameDay(t.date, date))
        .toList();
    if (_priorityFilter != 'Усі') {
      list = list.where((t) => t.priority == _priorityFilter).toList();
    }
    list.sort((a, b) => b.priorityWeight.compareTo(a.priorityWeight));
    return list;
  }

  // Усі справи конкретного дня (для екрану дня та календаря)
  List<TaskItem> getTasksForDate(DateTime date) {
    return _tasks.where((t) => _isSameDay(t.date, date)).toList();
  }

  int getActiveCountForDate(DateTime date) {
    return _tasks
        .where((t) => !t.isCompleted && _isSameDay(t.date, date))
        .length;
  }

  // Загальна кількість справ за місяць (вимога 4.1.10)
  int getTasksCountForMonth(int year, int month) {
    return _tasks
        .where((t) => t.date.year == year && t.date.month == month)
        .length;
  }

  // Валідація полів справи (вимоги 4.1.5, 4.1.6)
  String? _validateTaskFields(String title, String priority) {
    if (title.trim().isEmpty) {
      return 'Назва справи не може бути порожньою.';
    }
    const allowedPriorities = ['Високий', 'Середній', 'Низький'];
    if (!allowedPriorities.contains(priority)) {
      return 'Обрано некоректний рівень пріоритету.';
    }
    return null;
  }

  // CRUD: Створення нової справи з керуванням станом (вимога 4.1.5)
  Future<bool> addTask({
    required String title,
    required DateTime date,
    String? time,
    required String priority,
    required String notifyBefore,
  }) async {
    final validationError = _validateTaskFields(title, priority);
    if (validationError != null) {
      _operationStatus = TaskOperationStatus.error;
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _operationStatus = TaskOperationStatus.creating;
    _errorMessage = null;
    notifyListeners();

    try {
      final uid = _currentUid;
      final taskId = uid != null
          ? _tasksRepository.generateTaskId(uid)
          : DateTime.now().millisecondsSinceEpoch.toString();

      final newTask = TaskItem(
        id: taskId,
        title: title.trim(),
        date: DateTime(date.year, date.month, date.day),
        time: time,
        priority: priority,
        notifyBefore: notifyBefore,
        isCompleted: false,
        isOverdue: false,
      );

      if (uid != null) {
        // Firestore SDK автоматично кешує запис офлайн і синхронізує при появі мережі
        await _tasksRepository.addTask(uid, newTask);
      } else {
        _tasks.add(newTask);
        await _storage.saveTasks(_tasks);
      }

      _operationStatus = TaskOperationStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _operationStatus = TaskOperationStatus.error;
      _errorMessage = 'Помилка під час додавання справи: $e';
      notifyListeners();
      return false;
    }
  }

  // CRUD: Редагування існуючої справи з керуванням станом (вимога 4.1.6)
  Future<bool> updateTask(TaskItem updatedTask) async {
    final validationError =
    _validateTaskFields(updatedTask.title, updatedTask.priority);
    if (validationError != null) {
      _operationStatus = TaskOperationStatus.error;
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _operationStatus = TaskOperationStatus.updating;
    _errorMessage = null;
    notifyListeners();

    try {
      final sanitizedTask = updatedTask.copyWith(
        title: updatedTask.title.trim(),
      );

      final uid = _currentUid;
      if (uid != null) {
        await _tasksRepository.updateTask(uid, sanitizedTask);
      } else {
        final index = _tasks.indexWhere((t) => t.id == sanitizedTask.id);
        if (index != -1) {
          _tasks[index] = sanitizedTask;
          await _storage.saveTasks(_tasks);
        }
      }

      _operationStatus = TaskOperationStatus.success;
      notifyListeners();
      return true;
    } catch (e) {
      _operationStatus = TaskOperationStatus.error;
      _errorMessage = 'Помилка під час оновлення справи: $e';
      notifyListeners();
      return false;
    }
  }

  // CRUD: Відмітка справи як виконаної (вимога 4.1.8)
  Future<void> toggleTaskCompleted(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final current = _tasks[index];
      final nowCompleted = !current.isCompleted;
      final updated = current.copyWith(
        isCompleted: nowCompleted,
        completedAt: nowCompleted ? DateTime.now() : null,
        clearCompletedAt: !nowCompleted,
      );

      final uid = _currentUid;
      if (uid != null) {
        await _tasksRepository.updateTask(uid, updated);
      } else {
        _tasks[index] = updated;
        await _storage.saveTasks(_tasks);
        notifyListeners();
      }
    }
  }

  // CRUD: Видалення справи (вимога 4.1.11)
  Future<void> deleteTask(String taskId) async {
    final uid = _currentUid;
    if (uid != null) {
      await _tasksRepository.deleteTask(uid, taskId);
    } else {
      _tasks.removeWhere((t) => t.id == taskId);
      await _storage.saveTasks(_tasks);
      notifyListeners();
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _tasksSubscription?.cancel();
    super.dispose();
  }
}