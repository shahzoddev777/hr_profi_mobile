/// F46: Yangi → Qabul → Jarayonda → Tekshiruvda → Bajarildi
enum TaskStatus { yangi, qabul, jarayonda, tekshiruvda, bajarildi }

extension TaskStatusX on TaskStatus {
  String get label => const [
        'Yangi',
        'Qabul qilindi',
        'Jarayonda',
        'Tekshiruvda',
        'Bajarildi'
      ][index];
  String get action => const [
        '',
        'Qabul qilish',
        'Boshlash',
        'Tekshiruvga yuborish',
        'Bajarildi deb tasdiqlash'
      ][index];
}

enum TaskPriority { past, orta, yuqori }

extension TaskPriorityX on TaskPriority {
  String get label => const ['Past', "O'rta", 'Yuqori'][index];
}

class TaskItem {
  final int id;
  final String title;
  final String? description;
  final String? author;
  final String? assignee;
  final DateTime? deadline;
  final TaskStatus status;
  final TaskPriority priority;

  const TaskItem({
    required this.id,
    required this.title,
    this.description,
    this.author,
    this.assignee,
    this.deadline,
    this.status = TaskStatus.yangi,
    this.priority = TaskPriority.orta,
  });

  TaskItem copyWith({TaskStatus? status}) => TaskItem(
        id: id,
        title: title,
        description: description,
        author: author,
        assignee: assignee,
        deadline: deadline,
        status: status ?? this.status,
        priority: priority,
      );

  bool get overdue =>
      deadline != null &&
      status != TaskStatus.bajarildi &&
      deadline!.isBefore(DateTime.now());
}
