enum IssueStatus { coordinator, hr, approved, rejected }

extension IssueStatusX on IssueStatus {
  String get label =>
      const ['Koordinatorda', 'HR da', 'Tasdiqlandi', 'Rad etildi'][index];
}

enum RequestKind { attendanceIssue, leave }

class ApprovalRequest {
  final int id;
  final RequestKind kind;
  final String employeeName;
  final String? branch;
  final String? shift;
  final DateTime date;
  final String type;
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
        id: id,
        kind: kind,
        employeeName: employeeName,
        branch: branch,
        shift: shift,
        date: date,
        type: type,
        comment: comment,
        createdAt: createdAt,
        status: s,
      );

  bool get pending =>
      status == IssueStatus.coordinator || status == IssueStatus.hr;
}
