import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/approval_request.dart';
import '../models/approval_request_model.dart';

abstract class ApprovalDataSource {
  Future<List<ApprovalRequest>> list();
  Future<ApprovalRequest> decide(ApprovalRequest request,
      {required bool approve, String? comment});
}

class ApprovalApiDataSource implements ApprovalDataSource {
  final ApiClient api;
  ApprovalApiDataSource(this.api);

  @override
  Future<List<ApprovalRequest>> list() async {
    final a = asList(await api.get(Endpoints.approvalsIssues)).map(
        (j) => ApprovalRequestModel.fromJson(j, RequestKind.attendanceIssue));
    final b = asList(await api.get(Endpoints.approvalsLeaves))
        .map((j) => ApprovalRequestModel.fromJson(j, RequestKind.leave));
    return [...a, ...b]..sort((x, y) => y.createdAt.compareTo(x.createdAt));
  }

  @override
  Future<ApprovalRequest> decide(ApprovalRequest request,
      {required bool approve, String? comment}) async {
    final path = request.kind == RequestKind.attendanceIssue
        ? Endpoints.issueDecide(request.id)
        : Endpoints.leaveDecide(request.id);
    await api.post(path, {'approve': approve, 'comment': comment});
    return request
        .withStatus(approve ? IssueStatus.approved : IssueStatus.rejected);
  }
}

class ApprovalDemoDataSource implements ApprovalDataSource {
  final DemoStore store;
  ApprovalDemoDataSource(this.store);

  @override
  Future<List<ApprovalRequest>> list() => store.approvals();

  @override
  Future<ApprovalRequest> decide(ApprovalRequest request,
          {required bool approve, String? comment}) =>
      store.decide(request, approve: approve, comment: comment);
}
