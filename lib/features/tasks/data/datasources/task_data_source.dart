import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/task.dart';
import '../models/task_model.dart';

abstract class TaskDataSource {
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

class TaskApiDataSource implements TaskDataSource {
  final ApiClient api;
  TaskApiDataSource(this.api);

  @override
  Future<List<TaskItem>> myTasks() async =>
      asList(await api.get(Endpoints.myTasks)).map(TaskModel.fromJson).toList();

  @override
  Future<TaskItem> setStatus(TaskItem task, TaskStatus status) async {
    final d = await api.patch(
        Endpoints.taskStatus(task.id), {'status': taskStatusToApi(status)});
    return d is Map
        ? TaskModel.fromJson(asMap(d))
        : task.copyWith(status: status);
  }

  @override
  Future<List<TaskItem>> assigned() async =>
      asList(await api.get(Endpoints.assignedTasks))
          .map(TaskModel.fromJson)
          .toList();

  @override
  Future<void> create({
    required String title,
    String? description,
    DateTime? deadline,
    required TaskPriority priority,
    required List<int> assigneeIds,
  }) async {
    await api.post(Endpoints.tasks, {
      'title': title,
      'description': description,
      'deadline': deadline?.toUtc().toIso8601String(),
      'priority': priority.index,
      'assignee_ids': assigneeIds,
    });
  }
}

class TaskDemoDataSource implements TaskDataSource {
  final DemoStore store;
  TaskDemoDataSource(this.store);

  @override
  Future<List<TaskItem>> myTasks() => store.myTasks();

  @override
  Future<TaskItem> setStatus(TaskItem task, TaskStatus status) =>
      store.setTaskStatus(task, status);

  @override
  Future<List<TaskItem>> assigned() => store.assignedTasks();

  @override
  Future<void> create({
    required String title,
    String? description,
    DateTime? deadline,
    required TaskPriority priority,
    required List<int> assigneeIds,
  }) =>
      store.createTask(
          title: title,
          description: description,
          deadline: deadline,
          priority: priority,
          assigneeIds: assigneeIds);
}
