import 'dart:typed_data';

import 'api_client.dart';
import 'endpoints.dart';
import 'models.dart';
import 'repository.dart';

/// Haqiqiy backend. Javob formatlari TAXMIN — API ma'lumoti kelgach shu fayl
/// va models.dart dagi fromJson lar moslashtiriladi; ekranlar o'zgarmaydi.
class ApiRepository implements HrRepository {
  final ApiClient api;
  ApiRepository(this.api);

  @override
  bool get isDemo => false;

  List<Map<String, dynamic>> _list(dynamic d) {
    final l = d is Map ? (d['items'] ?? d['results'] ?? d['data'] ?? const []) : (d ?? const []);
    return (l as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Map<String, dynamic> _obj(dynamic d) => Map<String, dynamic>.from(d as Map);

  @override
  Future<ClientMeta> meta() async => ClientMeta.fromJson(_obj(await api.get(Endpoints.meta)));

  @override
  Future<UserProfile> login(String username, String password) async {
    await api.login(username, password);
    return UserProfile.fromJson(_obj(await api.get(Endpoints.me)));
  }

  @override
  Future<UserProfile?> restoreSession() async {
    if (api.accessToken == null && api.refreshCookie == null) return null;
    try {
      return UserProfile.fromJson(_obj(await api.get(Endpoints.me)));
    } on ApiException {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await api.post(Endpoints.logout);
    } catch (_) {}
    api.clearTokens();
  }

  @override
  Future<AttendanceDay?> today() async {
    final d = await api.get(Endpoints.attendanceToday);
    return d is Map ? AttendanceDay.fromJson(_obj(d)) : null;
  }

  @override
  Future<List<AttendanceDay>> history() async => _list(await api.get(Endpoints.attendanceHistory)).map(AttendanceDay.fromJson).toList();

  @override
  Future<AttendanceDay> check({required bool checkIn, double? lat, double? lng}) async => AttendanceDay.fromJson(
      _obj(await api.post(Endpoints.attendanceCheck, {'type': checkIn ? 'in' : 'out', 'lat': lat, 'lng': lng})));

  @override
  Future<List<ApprovalRequest>> myIssues() async =>
      _list(await api.get(Endpoints.attendanceIssuesMine)).map((j) => ApprovalRequest.fromJson(j, RequestKind.attendanceIssue)).toList();

  @override
  Future<void> createIssue({required DateTime date, required String type, required String comment}) =>
      api.post(Endpoints.attendanceIssues, {'date': date.toIso8601String().substring(0, 10), 'type': type, 'comment': comment});

  @override
  Future<List<TaskItem>> myTasks() async => _list(await api.get(Endpoints.myTasks)).map(TaskItem.fromJson).toList();

  @override
  Future<TaskItem> setTaskStatus(TaskItem task, TaskStatus status) async {
    final d = await api.patch(Endpoints.taskStatus(task.id), {'status': status.api});
    return d is Map ? TaskItem.fromJson(_obj(d)) : task.copyWith(status: status);
  }

  @override
  Future<List<AppNotification>> notifications() async => _list(await api.get(Endpoints.notifications)).map(AppNotification.fromJson).toList();

  @override
  Future<void> markRead(int id) => api.post(Endpoints.notificationRead(id));

  @override
  Future<List<Checklist>> myChecklists() async => _list(await api.get(Endpoints.myChecklists)).map(Checklist.fromJson).toList();

  @override
  Future<void> submitChecklist(Checklist c) => api.post(Endpoints.checklistSubmit(c.id), {
        'items': [for (final i in c.items) {'id': i.id, 'done': i.done}]
      });

  @override
  Future<List<LibraryDoc>> library() async => _list(await api.get(Endpoints.library)).map(LibraryDoc.fromJson).toList();

  @override
  Future<LibraryDoc> acknowledge(LibraryDoc d) async {
    await api.post(Endpoints.libraryAck(d.id));
    return d.ack();
  }

  @override
  Future<TeamSummary> teamSummary() async {
    final j = _obj(await api.get(Endpoints.teamSummary));
    int n(String k) => (j[k] as num?)?.toInt() ?? 0;
    return TeamSummary(
      total: n('total'),
      atWork: n('at_work'),
      late: n('late'),
      absent: n('absent'),
      off: n('off'),
      pendingApprovals: n('pending_approvals'),
      openTasks: n('open_tasks'),
      overdueTasks: n('overdue_tasks'),
      weekAttendancePct: ((j['week'] as List?) ?? const []).map((e) => (e as num).toInt()).toList(),
    );
  }

  @override
  Future<List<TeamMember>> team() async => _list(await api.get(Endpoints.team)).map(TeamMember.fromJson).toList();

  @override
  Future<List<ApprovalRequest>> approvals() async {
    final a = _list(await api.get(Endpoints.approvalsIssues)).map((j) => ApprovalRequest.fromJson(j, RequestKind.attendanceIssue));
    final b = _list(await api.get(Endpoints.approvalsLeaves)).map((j) => ApprovalRequest.fromJson(j, RequestKind.leave));
    return [...a, ...b]..sort((x, y) => y.createdAt.compareTo(x.createdAt));
  }

  @override
  Future<ApprovalRequest> decide(ApprovalRequest r, {required bool approve, String? comment}) async {
    final path = r.kind == RequestKind.attendanceIssue ? Endpoints.issueDecide(r.id) : Endpoints.leaveDecide(r.id);
    await api.post(path, {'approve': approve, 'comment': comment});
    return r.withStatus(approve ? IssueStatus.approved : IssueStatus.rejected);
  }

  @override
  Future<List<TaskItem>> assignedTasks() async => _list(await api.get(Endpoints.assignedTasks)).map(TaskItem.fromJson).toList();

  @override
  Future<void> createTask({required String title, String? description, DateTime? deadline, required TaskPriority priority, required List<int> assigneeIds}) =>
      api.post(Endpoints.tasks, {
        'title': title,
        'description': description,
        'deadline': deadline?.toUtc().toIso8601String(),
        'priority': priority.index,
        'assignee_ids': assigneeIds,
      });

  @override
  Future<CameraPairing> pairCamera(String code) async {
    final j = _obj(await api.post(Endpoints.cameraPair, {'code': code}));
    return CameraPairing(cameraId: '${j['id'] ?? j['camera_id']}', name: '${j['name'] ?? 'Telefon kamera'}');
  }

  @override
  Future<void> sendFrame(String cameraId, Uint8List jpeg) => api.postJpeg(Endpoints.cameraFrame(cameraId), jpeg);
}
