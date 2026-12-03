import 'dart:typed_data';

import 'models.dart';

/// Ilova faqat shu interfeys orqali ma'lumot oladi.
/// [DemoRepository] — namunaviy ma'lumot, [ApiRepository] — haqiqiy backend.
abstract class HrRepository {
  bool get isDemo;

  Future<ClientMeta> meta();
  Future<UserProfile> login(String username, String password);
  Future<UserProfile?> restoreSession();
  Future<void> logout();

  // Xodim
  Future<AttendanceDay?> today();
  Future<List<AttendanceDay>> history();
  Future<AttendanceDay> check({required bool checkIn, double? lat, double? lng});
  Future<List<ApprovalRequest>> myIssues();
  Future<void> createIssue({required DateTime date, required String type, required String comment});
  Future<List<TaskItem>> myTasks();
  Future<TaskItem> setTaskStatus(TaskItem task, TaskStatus status);
  Future<List<AppNotification>> notifications();
  Future<void> markRead(int id);
  Future<List<Checklist>> myChecklists();
  Future<void> submitChecklist(Checklist c);
  Future<List<LibraryDoc>> library();
  Future<LibraryDoc> acknowledge(LibraryDoc d);

  // Rahbar
  Future<TeamSummary> teamSummary();
  Future<List<TeamMember>> team();
  Future<List<ApprovalRequest>> approvals();
  Future<ApprovalRequest> decide(ApprovalRequest r, {required bool approve, String? comment});
  Future<List<TaskItem>> assignedTasks();
  Future<void> createTask({
    required String title,
    String? description,
    DateTime? deadline,
    required TaskPriority priority,
    required List<int> assigneeIds,
  });

  // Telefon-kamera (KAMERA-TELEFON.md)
  Future<CameraPairing> pairCamera(String code);
  Future<void> sendFrame(String cameraId, Uint8List jpeg);
}
