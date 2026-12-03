import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../../approvals/data/models/approval_request_model.dart';
import '../../../approvals/domain/entities/approval_request.dart';
import '../../domain/entities/attendance_day.dart';
import '../models/attendance_day_model.dart';

abstract class AttendanceDataSource {
  Future<AttendanceDay?> today();
  Future<List<AttendanceDay>> history();
  Future<AttendanceDay> check(
      {required bool checkIn, double? lat, double? lng});
  Future<List<ApprovalRequest>> myIssues();
  Future<void> createIssue(
      {required DateTime date, required String type, required String comment});
}

class AttendanceApiDataSource implements AttendanceDataSource {
  final ApiClient api;
  AttendanceApiDataSource(this.api);

  @override
  Future<AttendanceDay?> today() async {
    final d = await api.get(Endpoints.attendanceToday);
    return d is Map ? AttendanceDayModel.fromJson(asMap(d)) : null;
  }

  @override
  Future<List<AttendanceDay>> history() async =>
      asList(await api.get(Endpoints.attendanceHistory))
          .map(AttendanceDayModel.fromJson)
          .toList();

  @override
  Future<AttendanceDay> check(
          {required bool checkIn, double? lat, double? lng}) async =>
      AttendanceDayModel.fromJson(
        asMap(await api.post(Endpoints.attendanceCheck,
            {'type': checkIn ? 'in' : 'out', 'lat': lat, 'lng': lng})),
      );

  @override
  Future<List<ApprovalRequest>> myIssues() async => asList(
          await api.get(Endpoints.attendanceIssuesMine))
      .map((j) => ApprovalRequestModel.fromJson(j, RequestKind.attendanceIssue))
      .toList();

  @override
  Future<void> createIssue(
      {required DateTime date,
      required String type,
      required String comment}) async {
    await api.post(Endpoints.attendanceIssues, {
      'date': date.toIso8601String().substring(0, 10),
      'type': type,
      'comment': comment
    });
  }
}

class AttendanceDemoDataSource implements AttendanceDataSource {
  final DemoStore store;
  AttendanceDemoDataSource(this.store);

  @override
  Future<AttendanceDay?> today() => store.today();

  @override
  Future<List<AttendanceDay>> history() => store.history();

  @override
  Future<AttendanceDay> check(
          {required bool checkIn, double? lat, double? lng}) =>
      store.check(checkIn: checkIn, lat: lat, lng: lng);

  @override
  Future<List<ApprovalRequest>> myIssues() => store.myIssues();

  @override
  Future<void> createIssue(
          {required DateTime date,
          required String type,
          required String comment}) =>
      store.createIssue(date: date, type: type, comment: comment);
}
