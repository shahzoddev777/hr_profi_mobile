enum PresenceStatus { atWork, late, absent, left, off }

extension PresenceStatusX on PresenceStatus {
  String get label =>
      const ['Ishda', 'Kechikdi', 'Kelmadi', 'Ketdi', 'Dam olish'][index];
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
  final int score;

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
  final List<int> weekAttendancePct;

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
