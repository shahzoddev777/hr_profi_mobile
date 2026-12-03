import '../../../../core/utils/json.dart';
import '../../domain/entities/approval_request.dart';

class ApprovalRequestModel {
  static IssueStatus statusFromApi(String? s) {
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

  static ApprovalRequest fromJson(Map<String, dynamic> j, RequestKind kind) =>
      ApprovalRequest(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        kind: kind,
        employeeName: pick<String>(j, ['employee_name']) ??
            pick<String>(asJsonMap(j['employee']), ['full_name']) ??
            '',
        branch: pick<String>(j, ['branch_name']),
        shift: pick<String>(j, ['shift_name', 'shift']),
        date: jsonDate(j['date']) ?? DateTime.now(),
        type: pick<String>(j, ['type_label', 'type', 'reason']) ?? '',
        comment: pick<String>(j, ['comment', 'note']) ?? '',
        createdAt: jsonDate(j['created_at']) ?? DateTime.now(),
        status: statusFromApi(pick<String>(j, ['status'])),
      );
}
