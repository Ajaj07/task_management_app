import 'dart:math';
import '../models/task_model.dart';

/// Mock Task Service that simulates API calls.
/// In production, replace mock implementations with real API calls via ApiService.
class TaskService {
  // Simulated in-memory database
  final List<TaskModel> _tasks = [];
  bool _initialized = false;

  /// Simulates network delay
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 800));
  }

  /// Initialize with sample data
  void _initSampleData() {
    if (_initialized) return;
    _initialized = true;

    final now = DateTime.now();
    _tasks.addAll([
      TaskModel(
        id: '1',
        title: 'Design App Wireframes',
        description: 'Create wireframes for the new task management app including all screens and user flows.',
        status: TaskStatus.completed,
        dueDate: now.add(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      TaskModel(
        id: '2',
        title: 'Implement Authentication',
        description: 'Build login and registration screens with form validation and API integration.',
        status: TaskStatus.inProgress,
        dueDate: now.add(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      TaskModel(
        id: '3',
        title: 'Setup CI/CD Pipeline',
        description: 'Configure GitHub Actions for automated testing and deployment to Play Store.',
        status: TaskStatus.pending,
        dueDate: now.add(const Duration(days: 5)),
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      TaskModel(
        id: '4',
        title: 'Write Unit Tests',
        description: 'Add unit tests for models, services, and providers with at least 80% coverage.',
        status: TaskStatus.pending,
        dueDate: now.add(const Duration(days: 7)),
        createdAt: now,
      ),
      TaskModel(
        id: '5',
        title: 'API Documentation',
        description: 'Document all REST API endpoints with request/response examples using Swagger.',
        status: TaskStatus.pending,
        dueDate: now.add(const Duration(days: 3)),
        createdAt: now.subtract(const Duration(days: 4)),
      ),
    ]);
  }

  /// GET /tasks - Fetch all tasks
  Future<List<TaskModel>> fetchTasks({int page = 1, int limit = 10}) async {
    _initSampleData();
    await _simulateDelay();

    // Simulate pagination
    final start = (page - 1) * limit;
    if (start >= _tasks.length) return [];
    final end = (start + limit).clamp(0, _tasks.length);
    return List.from(_tasks.sublist(start, end));
  }

  /// POST /tasks - Create a new task
  Future<TaskModel> createTask({
    required String title,
    required String description,
    required TaskStatus status,
    required DateTime dueDate,
  }) async {
    _initSampleData();
    await _simulateDelay();

    final newTask = TaskModel(
      id: (Random().nextInt(99999) + 100).toString(),
      title: title,
      description: description,
      status: status,
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );

    _tasks.insert(0, newTask);
    return newTask;
  }

  /// PUT /tasks/:id - Update a task
  Future<TaskModel> updateTask(TaskModel task) async {
    _initSampleData();
    await _simulateDelay();

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) {
      throw Exception('Task not found');
    }

    _tasks[index] = task;
    return task;
  }

  /// DELETE /tasks/:id - Delete a task
  Future<void> deleteTask(String taskId) async {
    _initSampleData();
    await _simulateDelay();

    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) {
      throw Exception('Task not found');
    }

    _tasks.removeAt(index);
  }
}
