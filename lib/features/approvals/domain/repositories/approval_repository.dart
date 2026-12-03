import '../entities/approval_request.dart';

abstract class ApprovalRepository {
  Future<List<ApprovalRequest>> list();
  Future<ApprovalRequest> decide(ApprovalRequest request,
      {required bool approve, String? comment});
}
