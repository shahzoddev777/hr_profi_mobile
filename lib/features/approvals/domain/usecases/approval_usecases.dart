import '../../../../core/usecase/usecase.dart';
import '../entities/approval_request.dart';
import '../repositories/approval_repository.dart';

class DecideApprovalParams {
  final ApprovalRequest request;
  final bool approve;
  final String? comment;
  const DecideApprovalParams(this.request,
      {required this.approve, this.comment});
}

class GetApprovals implements UseCase<List<ApprovalRequest>, NoParams> {
  final ApprovalRepository _repo;
  GetApprovals(this._repo);
  @override
  Future<List<ApprovalRequest>> call(NoParams params) => _repo.list();
}

class DecideApproval implements UseCase<ApprovalRequest, DecideApprovalParams> {
  final ApprovalRepository _repo;
  DecideApproval(this._repo);
  @override
  Future<ApprovalRequest> call(DecideApprovalParams params) => _repo
      .decide(params.request, approve: params.approve, comment: params.comment);
}

class ApprovalUseCases {
  final GetApprovals _list;
  final DecideApproval _decide;

  ApprovalUseCases(ApprovalRepository repo)
      : _list = GetApprovals(repo),
        _decide = DecideApproval(repo);

  Future<List<ApprovalRequest>> list() => _list(const NoParams());
  Future<ApprovalRequest> decide(ApprovalRequest request,
          {required bool approve, String? comment}) =>
      _decide(
          DecideApprovalParams(request, approve: approve, comment: comment));
}
