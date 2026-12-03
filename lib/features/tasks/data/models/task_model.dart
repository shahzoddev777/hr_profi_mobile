import '../../../../core/utils/json.dart';
import '../../domain/entities/task.dart';

const _statusApi = ['new', 'accepted', 'in_progress', 'review', 'done'];

String taskStatusToApi(TaskStatus status) => _statusApi[status.index];

TaskStatus taskStatusFromApi(String? s) {
  final i = _statusApi.indexOf(s ?? 'new');
  return TaskStatus.values[i < 0 ? 0 : i];
}

class TaskModel {
  static TaskItem fromJson(Map<String, dynamic> j) => TaskItem(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        title: pick<String>(j, ['title']) ?? '',
        description: pick<String>(j, ['description', 'body']),
        author: pick<String>(j, ['author_name', 'created_by_name']),
        assignee: pick<String>(j, ['assignee_name']),
        deadline: jsonDate(j['deadline']),
        status: taskStatusFromApi(pick<String>(j, ['status'])),
        priority: TaskPriority
            .values[((pick<num>(j, ['priority']) ?? 1).toInt()).clamp(0, 2)],
      );
}
