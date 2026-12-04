import '../entities/hr_record.dart';
import '../entities/hr_section.dart';
import '../entities/org_unit.dart';

abstract class HrRepository {
  Future<OrgUnit> structure();
  Future<List<BranchLocation>> branches();
  Future<List<HrRecord>> records(HrSection section);
}
