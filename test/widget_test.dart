import 'package:flutter_test/flutter_test.dart';
import 'package:task_management_app/models/task_model.dart';

void main() {
  group('TaskModel Tests', () {
    test('TaskModel.fromJson creates correct model', () {
      final json = {
        'id': '1',
        'title': 'Test Task',
        'description': 'Test Description',
        'status': 'pending',
        'due_date': '2025-03-01T00:00:00.000Z',
        'created_at': '2025-02-26T00:00:00.000Z',
      };

      final task = TaskModel.fromJson(json);

      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.description, 'Test Description');
      expect(task.status, TaskStatus.pending);
    });

    test('TaskModel.toJson returns correct map', () {
      final task = TaskModel(
        id: '1',
        title: 'Test Task',
        description: 'Test Description',
        status: TaskStatus.inProgress,
        dueDate: DateTime(2025, 3, 1),
        createdAt: DateTime(2025, 2, 26),
      );

      final json = task.toJson();

      expect(json['id'], '1');
      expect(json['title'], 'Test Task');
      expect(json['status'], 'in_progress');
    });

    test('TaskModel.copyWith creates modified copy', () {
      final task = TaskModel(
        id: '1',
        title: 'Original',
        description: 'Original Description',
        status: TaskStatus.pending,
        dueDate: DateTime(2025, 3, 1),
        createdAt: DateTime(2025, 2, 26),
      );

      final updated = task.copyWith(
        title: 'Updated',
        status: TaskStatus.completed,
      );

      expect(updated.title, 'Updated');
      expect(updated.status, TaskStatus.completed);
      expect(updated.id, '1'); // unchanged
      expect(updated.description, 'Original Description'); // unchanged
    });

    test('TaskStatus extension methods work correctly', () {
      expect(TaskStatus.pending.label, 'Pending');
      expect(TaskStatus.inProgress.label, 'In Progress');
      expect(TaskStatus.completed.label, 'Completed');

      expect(TaskStatus.pending.toApiString(), 'pending');
      expect(TaskStatus.inProgress.toApiString(), 'in_progress');
      expect(TaskStatus.completed.toApiString(), 'completed');

      expect(TaskStatusExtension.fromString('pending'), TaskStatus.pending);
      expect(
        TaskStatusExtension.fromString('in_progress'),
        TaskStatus.inProgress,
      );
      expect(TaskStatusExtension.fromString('completed'), TaskStatus.completed);
    });
  });
}
