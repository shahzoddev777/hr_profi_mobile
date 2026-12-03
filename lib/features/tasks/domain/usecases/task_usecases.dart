import '../../../../core/usecase/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class SetTaskStatusParams {
  final TaskItem task;
  final TaskStatus status;
  const SetTaskStatusParams(this.task, this.status);
}

class CreateTaskParams {
  final String title;
  final String? description;
  final DateTime? deadline;
  final TaskPriority priority;
  final List<int> assigneeIds;
  const CreateTaskParams({
    required this.title,
    this.description,
    this.deadline,
    required this.priority,
    required this.assigneeIds,
  });
}

class GetMyTasks implements UseCase<List<TaskItem>, NoParams> {
  final TaskRepository _repo;
  GetMyTasks(this._repo);
  @override
  Future<List<TaskItem>> call(NoParams params) => _repo.myTasks();
}

class SetTaskStatus implements UseCase<TaskItem, SetTaskStatusParams> {
  final TaskRepository _repo;
  SetTaskStatus(this._repo);
  @override
  Future<TaskItem> call(SetTaskStatusParams params) =>
      _repo.setStatus(params.task, params.status);
}

class GetAssignedTasks implements UseCase<List<TaskItem>, NoParams> {
  final TaskRepository _repo;
  GetAssignedTasks(this._repo);
  @override
  Future<List<TaskItem>> call(NoParams params) => _repo.assigned();
}

class CreateTask implements UseCase<void, CreateTaskParams> {
  final TaskRepository _repo;
  CreateTask(this._repo);
  @override
  Future<void> call(CreateTaskParams params) => _repo.create(
        title: params.title,
        description: params.description,
        deadline: params.deadline,
        priority: params.priority,
        assigneeIds: params.assigneeIds,
      );
}

class TaskUseCases {
  final GetMyTasks _mine;
  final SetTaskStatus _setStatus;
  final GetAssignedTasks _assigned;
  final CreateTask _create;

  TaskUseCases(TaskRepository repo)
      : _mine = GetMyTasks(repo),
        _setStatus = SetTaskStatus(repo),
        _assigned = GetAssignedTasks(repo),
        _create = CreateTask(repo);

  Future<List<TaskItem>> myTasks() => _mine(const NoParams());
  Future<TaskItem> setStatus(TaskItem task, TaskStatus status) =>
      _setStatus(SetTaskStatusParams(task, status));
  Future<List<TaskItem>> assigned() => _assigned(const NoParams());
  Future<void> create({
    required String title,
    String? description,
    DateTime? deadline,
    required TaskPriority priority,
    required List<int> assigneeIds,
  }) =>
      _create(CreateTaskParams(
          title: title,
          description: description,
          deadline: deadline,
          priority: priority,
          assigneeIds: assigneeIds));
}
