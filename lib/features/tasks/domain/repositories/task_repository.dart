import '../entities/task.dart';

abstract class TaskRepository {
  Future<List<TaskItem>> myTasks();
  Future<TaskItem> setStatus(TaskItem task, TaskStatus status);
  Future<List<TaskItem>> assigned();
  Future<void> create({
    required String title,
    String? description,
    DateTime? deadline,
    required TaskPriority priority,
    required List<int> assigneeIds,
  });
}
