import 'dart:typed_data';

import '../../features/approvals/domain/entities/approval_request.dart';
import '../../features/attendance/domain/entities/attendance_day.dart';
import '../../features/auth/domain/entities/client_meta.dart';
import '../../features/auth/domain/entities/user_profile.dart';
import '../../features/auth/domain/entities/user_role.dart';
import '../../features/camera/domain/entities/camera_pairing.dart';
import '../../features/checklists/domain/entities/checklist.dart';
import '../../features/library/domain/entities/library_doc.dart';
import '../../features/notifications/domain/entities/app_notification.dart';
import '../../features/tasks/domain/entities/task.dart';
import '../../features/team/domain/entities/team.dart';

/// Namunaviy ma'lumot. Feature data source lari shu xotiradagi holatni baham ko'radi.
class DemoStore {
  final UserRole role;
  DemoStore(this.role) {
    _seed();
  }

  final _now = DateTime.now();
  DateTime _d(int daysAgo, [int h = 0, int m = 0]) =>
      DateTime(_now.year, _now.month, _now.day - daysAgo, h, m);

  Future<T> _delay<T>(T v) =>
      Future.delayed(const Duration(milliseconds: 250), () => v);

  late AttendanceDay? _today;
  late List<AttendanceDay> _history;
  late List<ApprovalRequest> _myIssues;
  late List<TaskItem> _tasks;
  late List<TaskItem> _assigned;
  late List<AppNotification> _notifications;
  late List<Checklist> _checklists;
  late List<LibraryDoc> _docs;
  late List<TeamMember> _team;
  late List<ApprovalRequest> _approvals;

  void _seed() {
    _today = null;
    _history = [
      for (var i = 1; i <= 24; i++)
        if (_d(i).weekday != DateTime.sunday)
          i == 6
              ? AttendanceDay(date: _d(i), absent: true, shift: '1-smena')
              : AttendanceDay(
                  date: _d(i),
                  checkIn: _d(i, 8, (i % 5 == 0) ? 17 : 52),
                  checkOut: _d(i, 17, 5 + i % 20),
                  lateMinutes: (i % 5 == 0) ? 17 : 0,
                  shift: '1-smena',
                ),
    ];
    _myIssues = [
      ApprovalRequest(
        id: 31,
        kind: RequestKind.attendanceIssue,
        employeeName: 'Dilnoza Karimova',
        branch: '7-filial (Chilonzor)',
        shift: '1-smena',
        date: _d(6),
        type: 'Face ID ishlamadi',
        comment: 'Ertalab Face ID tanimadi, koordinatorga qo\'ng\'iroq qildim.',
        createdAt: _d(6, 9, 10),
        status: IssueStatus.approved,
      ),
    ];
    _tasks = [
      TaskItem(
          id: 101,
          title: 'Sovuq zanjiri jurnalini to\'ldirish',
          description:
              'Muzlatkich haroratini 09:00 va 15:00 da yozing, rasm ilova qiling.',
          author: 'Bobur Toshmatov',
          deadline: _d(0, 15),
          status: TaskStatus.jarayonda,
          priority: TaskPriority.yuqori),
      TaskItem(
          id: 102,
          title: 'Vitrinadagi narxlarni yangilash',
          description: 'Yangi narx varaqasi bo\'yicha 2-javon.',
          author: 'Bobur Toshmatov',
          deadline: _d(-1, 12),
          status: TaskStatus.yangi),
      TaskItem(
          id: 103,
          title: 'GPP o\'quv testini topshirish',
          description: 'Platformadagi 20 savollik test, o\'tish bali 70.',
          author: 'Malika Rahimova (HR)',
          deadline: _d(-3, 18),
          status: TaskStatus.qabul,
          priority: TaskPriority.past),
      TaskItem(
          id: 104,
          title: 'Inventarizatsiya: A guruh dorilar',
          author: 'Bobur Toshmatov',
          deadline: _d(2, 18),
          status: TaskStatus.bajarildi),
    ];
    _assigned = [
      TaskItem(
          id: 201,
          title: 'Sovuq zanjiri jurnalini to\'ldirish',
          assignee: 'Dilnoza Karimova',
          deadline: _d(0, 15),
          status: TaskStatus.jarayonda,
          priority: TaskPriority.yuqori),
      TaskItem(
          id: 202,
          title: 'Kassa hisobotini topshirish',
          assignee: 'Jasur Aliyev',
          deadline: _d(1, 20),
          status: TaskStatus.yangi,
          priority: TaskPriority.yuqori),
      TaskItem(
          id: 203,
          title: 'Yangi stajyorga filialni ko\'rsatish',
          assignee: 'Sevara Nazarova',
          deadline: _d(-2, 10),
          status: TaskStatus.qabul),
      TaskItem(
          id: 204,
          title: 'Vitrinadagi narxlarni yangilash',
          assignee: 'Dilnoza Karimova',
          deadline: _d(-1, 12),
          status: TaskStatus.yangi),
      TaskItem(
          id: 205,
          title: 'Muddati o\'tgan dorilarni ajratish',
          assignee: 'Otabek Yusupov',
          deadline: _d(0, 18),
          status: TaskStatus.tekshiruvda),
      TaskItem(
          id: 206,
          title: 'Inventarizatsiya: A guruh dorilar',
          assignee: 'Dilnoza Karimova',
          deadline: _d(2, 18),
          status: TaskStatus.bajarildi),
    ];
    _notifications = [
      AppNotification(
          id: 1,
          title: 'Yangi topshiriq',
          body: 'Bobur Toshmatov: "Vitrinadagi narxlarni yangilash"',
          createdAt: _d(0, 9, 12),
          group: 'task'),
      AppNotification(
          id: 2,
          title: 'Hujjat bilan tanishing',
          body: 'Ichki tartib qoidalari (2-versiya) yangilandi',
          createdAt: _d(0, 8, 0),
          group: 'document'),
      AppNotification(
          id: 3,
          title: 'Davomat muammosi tasdiqlandi',
          body: 'HR davomatingizni tuzatdi',
          createdAt: _d(5, 14, 30),
          read: true,
          group: 'attendance'),
      AppNotification(
          id: 4,
          title: 'Attestatsiya ochildi',
          body: 'Oylik attestatsiya: 3 kun ichida topshiring',
          createdAt: _d(3, 10, 0),
          read: true,
          group: 'system'),
    ];
    _checklists = [
      Checklist(
          id: 1,
          title: 'Farmatsevt kunlik chek-listi',
          period: 'Kunlik',
          items: [
            ChecklistItem(
                id: 1, text: 'Ish joyi tozaligi va forma', done: true),
            ChecklistItem(
                id: 2,
                text: 'Muzlatkich harorati (2–8 °C) yozildi',
                done: true),
            ChecklistItem(
                id: 3,
                text: 'Kassa ochilishi va qoldiq tekshirildi',
                done: true),
            ChecklistItem(id: 4, text: 'Muddati yaqin dorilar ajratildi'),
            ChecklistItem(id: 5, text: 'Vitrina va narxlar tartibda'),
          ]),
      Checklist(
          id: 2,
          title: 'Haftalik sanitariya',
          period: 'Haftalik',
          items: [
            ChecklistItem(id: 6, text: 'Javonlar dezinfeksiya qilindi'),
            ChecklistItem(id: 7, text: 'Namlik jurnali tekshirildi'),
          ]),
    ];
    _docs = const [
      LibraryDoc(
          id: 1,
          title: 'Ichki tartib qoidalari',
          category: 'Siyosat va nizomlar',
          version: 2,
          requiresAck: true,
          body:
              '1. Ish vaqti smena jadvali bo\'yicha belgilanadi.\n2. Xodim ish joyiga smena boshlanishidan 10 daqiqa oldin keladi.\n3. Davomat Face ID yoki QR orqali belgilanadi.\n4. Kechikish va kelmaslik sababi koordinatorga 24 soat ichida yetkaziladi.'),
      LibraryDoc(
          id: 2,
          title: 'Farmatsevt lavozim majburiyatlari',
          category: 'Jarayonlar',
          requiresAck: true,
          acknowledged: true,
          body:
              'Dori vositalarini qabul qilish, saqlash va sotish GPP talablari asosida amalga oshiriladi.'),
      LibraryDoc(
          id: 3,
          title: 'Kompaniya missiyasi va qadriyatlari',
          category: 'Strategiya',
          body: 'Sog\'lom jamiyat uchun ishonchli dorixona.'),
      LibraryDoc(
          id: 4,
          title: 'Motivatsiya va KPI tizimi',
          category: 'Tizimlar',
          body:
              'Yig\'ma baho: davomat 30%, o\'qish 20%, attestatsiya 30%, intizom 20%.'),
      LibraryDoc(
          id: 5,
          title: 'Korporativ madaniyat',
          category: 'Madaniyat',
          body: 'Hurmat, ochiqlik, mas\'uliyat.'),
    ];
    _team = [
      TeamMember(
          id: 1,
          fullName: 'Dilnoza Karimova',
          position: 'Farmatsevt',
          branch: '7-filial (Chilonzor)',
          phone: '+998 90 123 45 67',
          presence: PresenceStatus.atWork,
          checkIn: _d(0, 8, 51),
          monthLateCount: 2,
          score: 86),
      TeamMember(
          id: 2,
          fullName: 'Jasur Aliyev',
          position: 'Katta farmatsevt',
          branch: '7-filial (Chilonzor)',
          phone: '+998 93 555 12 34',
          presence: PresenceStatus.late,
          checkIn: _d(0, 9, 24),
          lateMinutes: 24,
          monthLateCount: 5,
          score: 71),
      TeamMember(
          id: 3,
          fullName: 'Sevara Nazarova',
          position: 'Stajyor',
          branch: '12-filial (Yunusobod)',
          presence: PresenceStatus.atWork,
          checkIn: _d(0, 8, 40),
          score: 78),
      TeamMember(
          id: 4,
          fullName: 'Otabek Yusupov',
          position: 'Farmatsevt',
          branch: '12-filial (Yunusobod)',
          phone: '+998 97 777 00 11',
          presence: PresenceStatus.absent,
          monthAbsentCount: 3,
          monthLateCount: 1,
          score: 48),
      TeamMember(
          id: 5,
          fullName: 'Gulnora Ismoilova',
          position: 'Mudir',
          branch: '7-filial (Chilonzor)',
          presence: PresenceStatus.atWork,
          checkIn: _d(0, 8, 30),
          score: 92),
      TeamMember(
          id: 6,
          fullName: 'Sardor Qodirov',
          position: 'Farmatsevt',
          branch: '21-filial (Sergeli)',
          presence: PresenceStatus.late,
          checkIn: _d(0, 9, 8),
          lateMinutes: 8,
          monthLateCount: 3,
          score: 74),
      TeamMember(
          id: 7,
          fullName: 'Nodira Saidova',
          position: 'Farmatsevt',
          branch: '21-filial (Sergeli)',
          presence: PresenceStatus.off,
          score: 81),
      TeamMember(
          id: 8,
          fullName: 'Aziz Rahmonov',
          position: 'Kassir',
          branch: '12-filial (Yunusobod)',
          presence: PresenceStatus.atWork,
          checkIn: _d(0, 8, 55),
          score: 80),
    ];
    _approvals = [
      ApprovalRequest(
          id: 41,
          kind: RequestKind.attendanceIssue,
          employeeName: 'Jasur Aliyev',
          branch: '7-filial (Chilonzor)',
          shift: '1-smena',
          date: _d(0),
          type: 'Face ID ishlamadi',
          comment:
              '08:55 da keldim, Face ID 3 marta tanimadi. Skrinshot ilova qildim.',
          createdAt: _d(0, 9, 26)),
      ApprovalRequest(
          id: 42,
          kind: RequestKind.leave,
          employeeName: 'Otabek Yusupov',
          branch: '12-filial (Yunusobod)',
          shift: '1-smena',
          date: _d(0),
          type: 'Kasallik',
          comment: 'Isitmam bor, shifokorga boraman. Ma\'lumotnoma keltiraman.',
          createdAt: _d(0, 7, 40)),
      ApprovalRequest(
          id: 43,
          kind: RequestKind.leave,
          employeeName: 'Sardor Qodirov',
          branch: '21-filial (Sergeli)',
          shift: '2-smena',
          date: _d(-2),
          type: 'Oilaviy sabab',
          comment: 'Ukamning to\'yi, bir kunga javob so\'rayman.',
          createdAt: _d(1, 18, 5)),
      ApprovalRequest(
          id: 44,
          kind: RequestKind.attendanceIssue,
          employeeName: 'Sevara Nazarova',
          branch: '12-filial (Yunusobod)',
          shift: '1-smena',
          date: _d(2),
          type: 'Ketishni belgilashni unutdim',
          comment: '17:05 da ketdim, belgilashni unutibman.',
          createdAt: _d(1, 9, 0),
          status: IssueStatus.approved),
    ];
  }

  Future<ClientMeta> meta() => _delay(const ClientMeta(
      client: 'hr-profi',
      brandName: 'HR-Profi',
      tagline: 'Dorixona tarmog\'i uchun HR',
      plan: 'pro',
      version: '1.1.0'));

  Future<UserProfile> login(String username, String password) =>
      _delay(_profile());

  Future<UserProfile?> restoreSession() async => null;

  Future<void> logout() async {}

  UserProfile _profile() => role == UserRole.manager
      ? UserProfile(
          id: 2,
          fullName: 'Bobur Toshmatov',
          role: UserRole.manager,
          roleTitle: 'Koordinator',
          position: 'Hudud koordinatori',
          department: 'Dorixonalar tarmog\'i',
          branchName: '7-filial (Chilonzor)',
          phone: '+998 90 900 10 20',
          employeeNo: 'X-0042',
          hiredAt: DateTime(2022, 3, 1),
          managedBranches: const [
            '7-filial (Chilonzor)',
            '12-filial (Yunusobod)',
            '21-filial (Sergeli)'
          ],
          teamSize: 8,
          branchLat: 41.2856,
          branchLng: 69.2034)
      : UserProfile(
          id: 1,
          fullName: 'Dilnoza Karimova',
          role: UserRole.employee,
          roleTitle: 'Xodim',
          position: 'Farmatsevt',
          department: 'Dorixonalar tarmog\'i',
          branchName: '7-filial (Chilonzor)',
          phone: '+998 90 123 45 67',
          employeeNo: 'X-0318',
          hiredAt: DateTime(2024, 9, 16),
          branchLat: 41.2856,
          branchLng: 69.2034);

  Future<AttendanceDay?> today() => _delay(_today);

  Future<List<AttendanceDay>> history() => _delay(_history);

  Future<AttendanceDay> check(
      {required bool checkIn, double? lat, double? lng}) async {
    final now = DateTime.now();
    if (checkIn) {
      final start = DateTime(now.year, now.month, now.day, 9);
      final late = now.isAfter(start) ? now.difference(start).inMinutes : 0;
      _today = AttendanceDay(
          date: now, checkIn: now, lateMinutes: late, shift: '1-smena');
    } else {
      _today = AttendanceDay(
          date: now,
          checkIn: _today?.checkIn ?? now,
          checkOut: now,
          lateMinutes: _today?.lateMinutes ?? 0,
          shift: '1-smena');
    }
    return _delay(_today!);
  }

  Future<List<ApprovalRequest>> myIssues() => _delay(_myIssues);

  Future<void> createIssue(
      {required DateTime date,
      required String type,
      required String comment}) async {
    _myIssues.insert(
        0,
        ApprovalRequest(
            id: DateTime.now().millisecondsSinceEpoch,
            kind: RequestKind.attendanceIssue,
            employeeName: _profile().fullName,
            branch: _profile().branchName,
            date: date,
            type: type,
            comment: comment,
            createdAt: DateTime.now()));
    await _delay(null);
  }

  Future<List<TaskItem>> myTasks() => _delay(_tasks);

  Future<TaskItem> setTaskStatus(TaskItem task, TaskStatus status) async {
    final t = task.copyWith(status: status);
    for (final list in [_tasks, _assigned]) {
      final i = list.indexWhere((e) => e.id == task.id);
      if (i >= 0) list[i] = t;
    }
    return _delay(t);
  }

  Future<List<AppNotification>> notifications() => _delay(_notifications);

  Future<void> markRead(int id) async {
    final i = _notifications.indexWhere((e) => e.id == id);
    if (i >= 0) _notifications[i] = _notifications[i].markRead();
  }

  Future<List<Checklist>> myChecklists() => _delay(_checklists);

  Future<void> submitChecklist(Checklist c) async {
    c.submitted = true;
    await _delay(null);
  }

  Future<List<LibraryDoc>> library() => _delay(_docs);

  Future<LibraryDoc> acknowledge(LibraryDoc d) async {
    final a = d.ack();
    _docs = [for (final x in _docs) x.id == d.id ? a : x];
    return _delay(a);
  }

  Future<TeamSummary> teamSummary() {
    int c(PresenceStatus s) => _team.where((m) => m.presence == s).length;
    return _delay(TeamSummary(
      total: _team.length,
      atWork: c(PresenceStatus.atWork) + c(PresenceStatus.left),
      late: c(PresenceStatus.late),
      absent: c(PresenceStatus.absent),
      off: c(PresenceStatus.off),
      pendingApprovals: _approvals.where((a) => a.pending).length,
      openTasks:
          _assigned.where((t) => t.status != TaskStatus.bajarildi).length,
      overdueTasks: _assigned.where((t) => t.overdue).length,
      weekAttendancePct: const [92, 88, 95, 85, 90, 97, 86],
    ));
  }

  Future<List<TeamMember>> team() => _delay(_team);

  Future<List<ApprovalRequest>> approvals() => _delay(_approvals);

  Future<ApprovalRequest> decide(ApprovalRequest r,
      {required bool approve, String? comment}) async {
    final n =
        r.withStatus(approve ? IssueStatus.approved : IssueStatus.rejected);
    _approvals = [for (final x in _approvals) x.id == r.id ? n : x];
    return _delay(n);
  }

  Future<List<TaskItem>> assignedTasks() => _delay(_assigned);

  Future<void> createTask(
      {required String title,
      String? description,
      DateTime? deadline,
      required TaskPriority priority,
      required List<int> assigneeIds}) async {
    for (final id in assigneeIds) {
      final m = _team.firstWhere((e) => e.id == id);
      _assigned.insert(
          0,
          TaskItem(
              id: DateTime.now().microsecondsSinceEpoch + id,
              title: title,
              description: description,
              assignee: m.fullName,
              deadline: deadline,
              priority: priority));
    }
    await _delay(null);
  }

  Future<CameraPairing> pairCamera(String code) => _delay(
      const CameraPairing(cameraId: 'demo', name: '7-filial kassa telefoni'));

  Future<void> sendFrame(String cameraId, Uint8List jpeg) async {}
}
