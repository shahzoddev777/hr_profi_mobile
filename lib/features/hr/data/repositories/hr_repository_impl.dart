import '../../domain/entities/hr_record.dart';
import '../../domain/entities/hr_section.dart';
import '../../domain/entities/org_unit.dart';
import '../../domain/repositories/hr_repository.dart';
import '../datasources/hr_data_source.dart';

class HrRepositoryImpl implements HrRepository {
  final HrDataSource _source;
  HrRepositoryImpl(this._source);

  @override
  Future<OrgUnit> structure() => _source.structure();

  @override
  Future<List<BranchLocation>> branches() => _source.branches();

  @override
  Future<List<HrRecord>> records(HrSection section) =>
      _source.records(section);
}
