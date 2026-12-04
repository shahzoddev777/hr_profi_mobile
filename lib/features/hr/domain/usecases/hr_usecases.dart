import '../../../../core/usecase/usecase.dart';
import '../entities/hr_record.dart';
import '../entities/hr_section.dart';
import '../entities/org_unit.dart';
import '../repositories/hr_repository.dart';

class GetOrgStructure implements UseCase<OrgUnit, NoParams> {
  final HrRepository _repo;
  GetOrgStructure(this._repo);
  @override
  Future<OrgUnit> call(NoParams params) => _repo.structure();
}

class GetBranches implements UseCase<List<BranchLocation>, NoParams> {
  final HrRepository _repo;
  GetBranches(this._repo);
  @override
  Future<List<BranchLocation>> call(NoParams params) => _repo.branches();
}

class GetHrRecords implements UseCase<List<HrRecord>, HrSection> {
  final HrRepository _repo;
  GetHrRecords(this._repo);
  @override
  Future<List<HrRecord>> call(HrSection section) => _repo.records(section);
}

class HrUseCases {
  final GetOrgStructure _structure;
  final GetBranches _branches;
  final GetHrRecords _records;

  HrUseCases(HrRepository repo)
      : _structure = GetOrgStructure(repo),
        _branches = GetBranches(repo),
        _records = GetHrRecords(repo);

  Future<OrgUnit> structure() => _structure(const NoParams());
  Future<List<BranchLocation>> branches() => _branches(const NoParams());
  Future<List<HrRecord>> records(HrSection section) => _records(section);
}
