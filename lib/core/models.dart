import 'package:flutter/material.dart';

T? _pick<T>(Map<String, dynamic> j, List<String> keys) {
  for (final k in keys) {
    final v = j[k];
    if (v is T) return v;
  }
  return null;
}

DateTime? _dt(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
Map<String, dynamic> _map(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

Color? parseHex(String? hex) {
  if (hex == null) return null;
  final h = hex.replaceFirst('#', '');
  if (h.length != 6) return null;
  final v = int.tryParse(h, radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

/// `GET /api/v1/meta` — mijoz brendi va yoqilgan modullar (client.yaml).
class ClientMeta {
  final String client;
  final String brandName;
  final String? tagline;
  final Color primary;
  final Color accent;
  final String? version;
  final String? plan;

  /// null — cheklov yo'q (CLIENT-YAML.md: "yozilmagan modul yoqilgan").
  final Set<String>? enabledModules;
  final Set<String> disabledModules;

  const ClientMeta({
    required this.client,
    required this.brandName,
    this.tagline,
    this.primary = const Color(0xFF0F766E),
    this.accent = const Color(0xFFF97316),
    this.version,
    this.plan,
    this.enabledModules,
    this.disabledModules = const {},
  });

  bool has(String module) {
    if (disabledModules.contains(module)) return false;
    return enabledModules == null || enabledModules!.contains(module);
  }

  factory ClientMeta.fromJson(Map<String, dynamic> j) {
    final brand = _map(j['brand']);
    Set<String>? enabled;
    final disabled = <String>{};
    final m = j['modules'];
    if (m is Map) {
      m.forEach((k, v) {
        if (v == false) disabled.add('$k');
      });
    } else if (m is List) {
      enabled = m.map((e) => '$e').toSet();
    }
    return ClientMeta(
      client: _pick<String>(j, ['client', 'name']) ?? 'hr-profi',
      brandName: _pick<String>(brand, ['name']) ?? 'HR-Profi',
      tagline: _pick<String>(brand, ['tagline']),
      primary: parseHex(_pick<String>(brand, ['primary'])) ?? const Color(0xFF0F766E),
      accent: parseHex(_pick<String>(brand, ['accent'])) ?? const Color(0xFFF97316),
      version: _pick<String>(j, ['version']),
      plan: _pick<String>(j, ['plan']),
      enabledModules: enabled,
      disabledModules: disabled,
    );
  }
}

/// Ilovada ikki xil profil: xodim va rahbar (koordinator, mudir, HR).
enum UserRole { employee, manager }

class UserProfile {
  final int id;
  final String fullName;
  final UserRole role;
  final String roleTitle; // "Farmatsevt", "Koordinator", "HR menejer" ...
  final String? position;
  final String? department;
  final String? branchName;
  final double? branchLat;
  final double? branchLng;
  final double branchRadiusM;
  final String? phone;
  final String? employeeNo;
  final DateTime? hiredAt;
  final List<String> managedBranches;
  final int teamSize;
  final Set<String> permissions;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.role,
    required this.roleTitle,
    this.position,
    this.department,
    this.branchName,
    this.branchLat,
    this.branchLng,
    this.branchRadiusM = 100, // F32: hozir 100 m
    this.phone,
    this.employeeNo,
    this.hiredAt,
    this.managedBranches = const [],
    this.teamSize = 0,
    this.permissions = const {},
  });

  bool get isManager => role == UserRole.manager;

  String get initials {
    final p = fullName.trim().split(RegExp(r'\s+'));
    if (p.isEmpty || p.first.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }

  /// Rahbar deb hisoblash: rol nomi yoki boshqaruv ruxsatlari (TAXMIN — backend bilan aniqlanadi).
  static const _managerRoles = {'founder', 'hrd', 'hr', 'hr_manager', 'coordinator', 'manager', 'head', 'auditor'};

  factory UserProfile.fromJson(Map<String, dynamic> j) {
    final emp = j['employee'] is Map ? _map(j['employee']) : j;
    final br = _map(emp['branch']);
    final perms = ((j['permissions'] as List?) ?? const []).map((e) => '$e').toSet();
    final roles = ((j['roles'] as List?) ?? const [])
        .map((e) => e is Map ? '${e['code'] ?? e['name']}' : '$e')
        .map((e) => e.toLowerCase())
        .toList();
    final isManager = roles.any(_managerRoles.contains) ||
        perms.any((p) => p == '*' || p.startsWith('attendance.manage') || p.startsWith('tasks.manage') || p.startsWith('employees.read'));
    return UserProfile(
      id: (_pick<num>(j, ['id']) ?? 0).toInt(),
      fullName: _pick<String>(emp, ['full_name', 'name']) ?? _pick<String>(j, ['full_name', 'username', 'login']) ?? '',
      role: isManager ? UserRole.manager : UserRole.employee,
      roleTitle: _pick<String>(j, ['role_title']) ?? (roles.isNotEmpty ? roles.first : (isManager ? 'Rahbar' : 'Xodim')),
      position: _pick<String>(emp, ['position_name', 'position']),
      department: _pick<String>(emp, ['department_name', 'department']),
      branchName: _pick<String>(br, ['name']) ?? _pick<String>(emp, ['branch_name']),
      branchLat: _pick<num>(br, ['lat', 'latitude'])?.toDouble(),
      branchLng: _pick<num>(br, ['lng', 'lon', 'longitude'])?.toDouble(),
      branchRadiusM: (_pick<num>(br, ['radius', 'radius_m', 'geofence_radius']) ?? 100).toDouble(),
      phone: _pick<String>(emp, ['phone']),
      employeeNo: _pick<String>(emp, ['employee_no']),
      hiredAt: _dt(emp['hired_at'] ?? emp['hire_date']),
      managedBranches: ((j['managed_branches'] as List?) ?? const []).map((e) => e is Map ? '${e['name']}' : '$e').toList(),
      teamSize: (_pick<num>(j, ['team_size']) ?? 0).toInt(),
      permissions: perms,
    );
  }
}

class AttendanceDay {
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int lateMinutes;
  final String? shift;
  final bool absent;

  const AttendanceDay({required this.date, this.checkIn, this.checkOut, this.lateMinutes = 0, this.shift, this.absent = false});

  bool get isLate => lateMinutes > 0;
  bool get atWork => checkIn != null && checkOut == null;

  Duration get worked {
    if (checkIn == null) return Duration.zero;
    return (checkOut ?? DateTime.now()).difference(checkIn!);
  }

  factory AttendanceDay.fromJson(Map<String, dynamic> j) => AttendanceDay(
        date: _dt(j['date']) ?? DateTime.now(),
        checkIn: _dt(j['check_in'] ?? j['came_at']),
        checkOut: _dt(j['check_out'] ?? j['left_at']),
        lateMinutes: (_pick<num>(j, ['late_minutes', 'late']) ?? 0).toInt(),
        shift: _pick<String>(j, ['shift', 'shift_name']),
        absent: j['absent'] == true,
      );
}

/// F32: xodim → koordinator → HR → davomat tuzatiladi
enum IssueStatus { coordinator, hr, approved, rejected }

extension IssueStatusX on IssueStatus {
  String get label => const ['Koordinatorda', 'HR da', 'Tasdiqlandi', 'Rad etildi'][index];
  static IssueStatus fromApi(String? s) {
    switch (s) {
      case 'hr':
      case 'pending_hr':
        return IssueStatus.hr;
      case 'approved':
        return IssueStatus.approved;
      case 'rejected':
        return IssueStatus.rejected;
    }
    return IssueStatus.coordinator;
  }
}

/// Tasdiqlash so'rovi: davomat muammosi (F32) yoki javob olish (F42).
enum RequestKind { attendanceIssue, leave }

class ApprovalRequest {
  final int id;
  final RequestKind kind;
  final String employeeName;
  final String? branch;
  final String? shift;
  final DateTime date;
  final String type; // "Face ID ishlamadi", "Oilaviy sabab" ...
  final String comment;
  final DateTime createdAt;
  final IssueStatus status;

  const ApprovalRequest({
    required this.id,
    required this.kind,
    required this.employeeName,
    this.branch,
    this.shift,
    required this.date,
    required this.type,
    required this.comment,
    required this.createdAt,
    this.status = IssueStatus.coordinator,
  });

  ApprovalRequest withStatus(IssueStatus s) => ApprovalRequest(
      id: id, kind: kind, employeeName: employeeName, branch: branch, shift: shift, date: date, type: type, comment: comment, createdAt: createdAt, status: s);

  bool get pending => status == IssueStatus.coordinator || status == IssueStatus.hr;

  factory ApprovalRequest.fromJson(Map<String, dynamic> j, RequestKind kind) => ApprovalRequest(
        id: (_pick<num>(j, ['id']) ?? 0).toInt(),
        kind: kind,
        employeeName: _pick<String>(j, ['employee_name']) ?? _pick<String>(_map(j['employee']), ['full_name']) ?? '',
        branch: _pick<String>(j, ['branch_name']),
        shift: _pick<String>(j, ['shift_name', 'shift']),
        date: _dt(j['date']) ?? DateTime.now(),
        type: _pick<String>(j, ['type_label', 'type', 'reason']) ?? '',
        comment: _pick<String>(j, ['comment', 'note']) ?? '',
        createdAt: _dt(j['created_at']) ?? DateTime.now(),
        status: IssueStatusX.fromApi(_pick<String>(j, ['status'])),
      );
}

/// F46: Yangi → Qabul → Jarayonda → Tekshiruvda → Bajarildi
enum TaskStatus { yangi, qabul, jarayonda, tekshiruvda, bajarildi }

extension TaskStatusX on TaskStatus {
  String get label => const ['Yangi', 'Qabul qilindi', 'Jarayonda', 'Tekshiruvda', 'Bajarildi'][index];
  String get api => const ['new', 'accepted', 'in_progress', 'review', 'done'][index];
  String get action => const ['', 'Qabul qilish', 'Boshlash', 'Tekshiruvga yuborish', 'Bajarildi deb tasdiqlash'][index];

  static TaskStatus fromApi(String? s) {
    final i = const ['new', 'accepted', 'in_progress', 'review', 'done'].indexOf(s ?? 'new');
    return TaskStatus.values[i < 0 ? 0 : i];
  }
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
      id: id, title: title, description: description, author: author, assignee: assignee, deadline: deadline, status: status ?? this.status, priority: priority);

  bool get overdue => deadline != null && status != TaskStatus.bajarildi && deadline!.isBefore(DateTime.now());

  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: (_pick<num>(j, ['id']) ?? 0).toInt(),
        title: _pick<String>(j, ['title']) ?? '',
        description: _pick<String>(j, ['description', 'body']),
        author: _pick<String>(j, ['author_name', 'created_by_name']),
        assignee: _pick<String>(j, ['assignee_name']),
        deadline: _dt(j['deadline']),
        status: TaskStatusX.fromApi(_pick<String>(j, ['status'])),
        priority: TaskPriority.values[((_pick<num>(j, ['priority']) ?? 1).toInt()).clamp(0, 2)],
      );
}

class AppNotification {
  final int id;
  final String title;
  final String? body;
  final DateTime createdAt;
  final bool read;
  final String group; // task, attendance, document, system

  const AppNotification({required this.id, required this.title, this.body, required this.createdAt, this.read = false, this.group = 'system'});

  AppNotification markRead() => AppNotification(id: id, title: title, body: body, createdAt: createdAt, read: true, group: group);

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: (_pick<num>(j, ['id']) ?? 0).toInt(),
        title: _pick<String>(j, ['title']) ?? '',
        body: _pick<String>(j, ['body', 'text']),
        createdAt: _dt(j['created_at']) ?? DateTime.now(),
        read: j['read'] == true || j['is_read'] == true,
        group: _pick<String>(j, ['group', 'type']) ?? 'system',
      );
}

class ChecklistItem {
  final int id;
  final String text;
  bool done;
  ChecklistItem({required this.id, required this.text, this.done = false});

  factory ChecklistItem.fromJson(Map<String, dynamic> j) =>
      ChecklistItem(id: (_pick<num>(j, ['id']) ?? 0).toInt(), text: _pick<String>(j, ['text', 'title']) ?? '', done: j['done'] == true);
}

class Checklist {
  final int id;
  final String title;
  final String period;
  final List<ChecklistItem> items;
  bool submitted;

  Checklist({required this.id, required this.title, required this.period, required this.items, this.submitted = false});

  int get doneCount => items.where((e) => e.done).length;
  double get progress => items.isEmpty ? 0 : doneCount / items.length;

  factory Checklist.fromJson(Map<String, dynamic> j) => Checklist(
        id: (_pick<num>(j, ['id']) ?? 0).toInt(),
        title: _pick<String>(j, ['title', 'name']) ?? '',
        period: _pick<String>(j, ['period']) == 'weekly' ? 'Haftalik' : 'Kunlik',
        items: ((j['items'] as List?) ?? const []).map((e) => ChecklistItem.fromJson(_map(e))).toList(),
        submitted: j['submitted'] == true,
      );
}

class LibraryDoc {
  final int id;
  final String title;
  final String category;
  final String? body;
  final int version;
  final bool requiresAck;
  final bool acknowledged;

  const LibraryDoc({
    required this.id,
    required this.title,
    required this.category,
    this.body,
    this.version = 1,
    this.requiresAck = false,
    this.acknowledged = false,
  });

  LibraryDoc ack() => LibraryDoc(id: id, title: title, category: category, body: body, version: version, requiresAck: requiresAck, acknowledged: true);

  factory LibraryDoc.fromJson(Map<String, dynamic> j) => LibraryDoc(
        id: (_pick<num>(j, ['id']) ?? 0).toInt(),
        title: _pick<String>(j, ['title']) ?? '',
        category: _pick<String>(j, ['category_name', 'category']) ?? 'Boshqa',
        body: _pick<String>(j, ['body', 'text']),
        version: (_pick<num>(j, ['version']) ?? 1).toInt(),
        requiresAck: j['requires_ack'] == true,
        acknowledged: j['acknowledged'] == true,
      );
}

enum PresenceStatus { atWork, late, absent, left, off }

extension PresenceStatusX on PresenceStatus {
  String get label => const ['Ishda', 'Kechikdi', 'Kelmadi', 'Ketdi', 'Dam olish'][index];
  static PresenceStatus fromApi(String? s) {
    const m = {'at_work': 0, 'late': 1, 'absent': 2, 'left': 3, 'off': 4};
    return PresenceStatus.values[m[s] ?? 4];
  }
}

class TeamMember {
  final int id;
  final String fullName;
  final String position;
  final String branch;
  final String? phone;
  final PresenceStatus presence;
  final DateTime? checkIn;
  final int lateMinutes;
  final int monthLateCount;
  final int monthAbsentCount;
  final int score; // yig'ma baho (F37)

  const TeamMember({
    required this.id,
    required this.fullName,
    required this.position,
    required this.branch,
    this.phone,
    this.presence = PresenceStatus.off,
    this.checkIn,
    this.lateMinutes = 0,
    this.monthLateCount = 0,
    this.monthAbsentCount = 0,
    this.score = 0,
  });

  String get initials {
    final p = fullName.trim().split(RegExp(r'\s+'));
    return (p.first[0] + (p.length > 1 ? p[1][0] : '')).toUpperCase();
  }

  factory TeamMember.fromJson(Map<String, dynamic> j) => TeamMember(
        id: (_pick<num>(j, ['id']) ?? 0).toInt(),
        fullName: _pick<String>(j, ['full_name']) ?? '',
        position: _pick<String>(j, ['position_name', 'position']) ?? '',
        branch: _pick<String>(j, ['branch_name', 'branch']) ?? '',
        phone: _pick<String>(j, ['phone']),
        presence: PresenceStatusX.fromApi(_pick<String>(j, ['presence', 'status'])),
        checkIn: _dt(j['check_in']),
        lateMinutes: (_pick<num>(j, ['late_minutes']) ?? 0).toInt(),
        monthLateCount: (_pick<num>(j, ['month_late']) ?? 0).toInt(),
        monthAbsentCount: (_pick<num>(j, ['month_absent']) ?? 0).toInt(),
        score: (_pick<num>(j, ['score']) ?? 0).toInt(),
      );
}

class TeamSummary {
  final int total;
  final int atWork;
  final int late;
  final int absent;
  final int off;
  final int pendingApprovals;
  final int openTasks;
  final int overdueTasks;
  final List<int> weekAttendancePct; // so'nggi 7 kun, %

  const TeamSummary({
    required this.total,
    required this.atWork,
    required this.late,
    required this.absent,
    required this.off,
    required this.pendingApprovals,
    required this.openTasks,
    required this.overdueTasks,
    this.weekAttendancePct = const [],
  });

  int get expected => total - off;
  double get attendanceRate => expected == 0 ? 0 : (atWork + late) / expected;
}

class CameraPairing {
  final String cameraId;
  final String name;
  const CameraPairing({required this.cameraId, required this.name});
}
