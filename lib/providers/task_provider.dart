import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

enum TaskLoadState { initial, loading, loaded, empty, error }

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  List<TaskModel> _tasks = [];
  TaskLoadState _state = TaskLoadState.initial;
  String? _errorMessage;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  List<TaskModel> get tasks => _tasks;
  TaskLoadState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  /// Fetch tasks (initial load or refresh)
  Future<void> fetchTasks({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
    }

    _state = TaskLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _taskService.fetchTasks(page: 1, limit: 10);
      _tasks = result;
      _currentPage = 1;
      _hasMore = result.length >= 10;

      _state = _tasks.isEmpty ? TaskLoadState.empty : TaskLoadState.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _state = TaskLoadState.error;
    }
    notifyListeners();
  }

  /// Load more tasks (pagination)
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      final result = await _taskService.fetchTasks(
        page: _currentPage,
        limit: 10,
      );
      _tasks.addAll(result);
      _hasMore = result.length >= 10;
    } catch (e) {
      _currentPage--;
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  /// Create a new task
  Future<bool> createTask({
    required String title,
    required String description,
    required TaskStatus status,
    required DateTime dueDate,
  }) async {
    try {
      final newTask = await _taskService.createTask(
        title: title,
        description: description,
        status: status,
        dueDate: dueDate,
      );
      _tasks.insert(0, newTask);
      _state = TaskLoadState.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Update an existing task
  Future<bool> updateTask(TaskModel task) async {
    try {
      final updated = await _taskService.updateTask(task);
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Delete a task
  Future<bool> deleteTask(String taskId) async {
    try {
      await _taskService.deleteTask(taskId);
      _tasks.removeWhere((t) => t.id == taskId);
      if (_tasks.isEmpty) {
        _state = TaskLoadState.empty;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Filter tasks by status
  List<TaskModel> getFilteredTasks(TaskStatus? statusFilter) {
    if (statusFilter == null) return _tasks;
    return _tasks.where((t) => t.status == statusFilter).toList();
  }
}
