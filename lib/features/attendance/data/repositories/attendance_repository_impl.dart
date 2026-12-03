import '../../../approvals/domain/entities/approval_request.dart';
import '../../domain/entities/attendance_day.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_data_source.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceDataSource _source;
  AttendanceRepositoryImpl(this._source);

  @override
  Future<AttendanceDay?> today() => _source.today();

  @override
  Future<List<AttendanceDay>> history() => _source.history();

  @override
  Future<AttendanceDay> check(
          {required bool checkIn, double? lat, double? lng}) =>
      _source.check(checkIn: checkIn, lat: lat, lng: lng);

  @override
  Future<List<ApprovalRequest>> myIssues() => _source.myIssues();

  @override
  Future<void> createIssue(
          {required DateTime date,
          required String type,
          required String comment}) =>
      _source.createIssue(date: date, type: type, comment: comment);
}
