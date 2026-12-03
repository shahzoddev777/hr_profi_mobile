import '../../domain/entities/approval_request.dart';
import '../../domain/repositories/approval_repository.dart';
import '../datasources/approval_data_source.dart';

class ApprovalRepositoryImpl implements ApprovalRepository {
  final ApprovalDataSource _source;
  ApprovalRepositoryImpl(this._source);

  @override
  Future<List<ApprovalRequest>> list() => _source.list();

  @override
  Future<ApprovalRequest> decide(ApprovalRequest request,
          {required bool approve, String? comment}) =>
      _source.decide(request, approve: approve, comment: comment);
}
