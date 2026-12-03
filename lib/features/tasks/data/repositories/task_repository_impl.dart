import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_data_source.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskDataSource _source;
  TaskRepositoryImpl(this._source);

  @override
  Future<List<TaskItem>> myTasks() => _source.myTasks();

  @override
  Future<TaskItem> setStatus(TaskItem task, TaskStatus status) =>
      _source.setStatus(task, status);

  @override
  Future<List<TaskItem>> assigned() => _source.assigned();

  @override
  Future<void> create({
    required String title,
    String? description,
    DateTime? deadline,
    required TaskPriority priority,
    required List<int> assigneeIds,
  }) =>
      _source.create(
          title: title,
          description: description,
          deadline: deadline,
          priority: priority,
          assigneeIds: assigneeIds);
}
