import '../../../../core/utils/json.dart';
import '../../domain/entities/team.dart';

class TeamModel {
  static PresenceStatus presenceFromApi(String? s) {
    const m = {'at_work': 0, 'late': 1, 'absent': 2, 'left': 3, 'off': 4};
    return PresenceStatus.values[m[s] ?? 4];
  }

  static TeamMember memberFromJson(Map<String, dynamic> j) => TeamMember(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        fullName: pick<String>(j, ['full_name']) ?? '',
        position: pick<String>(j, ['position_name', 'position']) ?? '',
        branch: pick<String>(j, ['branch_name', 'branch']) ?? '',
        phone: pick<String>(j, ['phone']),
        presence: presenceFromApi(pick<String>(j, ['presence', 'status'])),
        checkIn: jsonDate(j['check_in']),
        lateMinutes: (pick<num>(j, ['late_minutes']) ?? 0).toInt(),
        monthLateCount: (pick<num>(j, ['month_late']) ?? 0).toInt(),
        monthAbsentCount: (pick<num>(j, ['month_absent']) ?? 0).toInt(),
        score: (pick<num>(j, ['score']) ?? 0).toInt(),
      );

  static TeamSummary summaryFromJson(Map<String, dynamic> j) {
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
      weekAttendancePct: ((j['week'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
    );
  }
}
