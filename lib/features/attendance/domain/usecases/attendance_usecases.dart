import '../../../../core/usecase/usecase.dart';
import '../../../approvals/domain/entities/approval_request.dart';
import '../entities/attendance_day.dart';
import '../repositories/attendance_repository.dart';

class CheckAttendanceParams {
  final bool checkIn;
  final double? lat;
  final double? lng;
  const CheckAttendanceParams({required this.checkIn, this.lat, this.lng});
}

class CreateIssueParams {
  final DateTime date;
  final String type;
  final String comment;
  const CreateIssueParams(
      {required this.date, required this.type, required this.comment});
}

class GetTodayAttendance implements UseCase<AttendanceDay?, NoParams> {
  final AttendanceRepository _repo;
  GetTodayAttendance(this._repo);
  @override
  Future<AttendanceDay?> call(NoParams params) => _repo.today();
}

class GetAttendanceHistory implements UseCase<List<AttendanceDay>, NoParams> {
  final AttendanceRepository _repo;
  GetAttendanceHistory(this._repo);
  @override
  Future<List<AttendanceDay>> call(NoParams params) => _repo.history();
}

class CheckAttendance implements UseCase<AttendanceDay, CheckAttendanceParams> {
  final AttendanceRepository _repo;
  CheckAttendance(this._repo);
  @override
  Future<AttendanceDay> call(CheckAttendanceParams params) =>
      _repo.check(checkIn: params.checkIn, lat: params.lat, lng: params.lng);
}

class GetMyIssues implements UseCase<List<ApprovalRequest>, NoParams> {
  final AttendanceRepository _repo;
  GetMyIssues(this._repo);
  @override
  Future<List<ApprovalRequest>> call(NoParams params) => _repo.myIssues();
}

class CreateAttendanceIssue implements UseCase<void, CreateIssueParams> {
  final AttendanceRepository _repo;
  CreateAttendanceIssue(this._repo);
  @override
  Future<void> call(CreateIssueParams params) => _repo.createIssue(
      date: params.date, type: params.type, comment: params.comment);
}

class AttendanceUseCases {
  final GetTodayAttendance _today;
  final GetAttendanceHistory _history;
  final CheckAttendance _check;
  final GetMyIssues _issues;
  final CreateAttendanceIssue _createIssue;

  AttendanceUseCases(AttendanceRepository repo)
      : _today = GetTodayAttendance(repo),
        _history = GetAttendanceHistory(repo),
        _check = CheckAttendance(repo),
        _issues = GetMyIssues(repo),
        _createIssue = CreateAttendanceIssue(repo);

  Future<AttendanceDay?> today() => _today(const NoParams());
  Future<List<AttendanceDay>> history() => _history(const NoParams());
  Future<AttendanceDay> check(
          {required bool checkIn, double? lat, double? lng}) =>
      _check(CheckAttendanceParams(checkIn: checkIn, lat: lat, lng: lng));
  Future<List<ApprovalRequest>> myIssues() => _issues(const NoParams());
  Future<void> createIssue(
          {required DateTime date,
          required String type,
          required String comment}) =>
      _createIssue(CreateIssueParams(date: date, type: type, comment: comment));
}
