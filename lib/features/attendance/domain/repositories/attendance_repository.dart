import '../../../approvals/domain/entities/approval_request.dart';
import '../entities/attendance_day.dart';

abstract class AttendanceRepository {
  Future<AttendanceDay?> today();
  Future<List<AttendanceDay>> history();
  Future<AttendanceDay> check(
      {required bool checkIn, double? lat, double? lng});
  Future<List<ApprovalRequest>> myIssues();
  Future<void> createIssue(
      {required DateTime date, required String type, required String comment});
}
