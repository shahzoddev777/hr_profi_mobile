import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/hr_record.dart';
import '../../domain/entities/hr_section.dart';
import '../../domain/entities/org_unit.dart';
import '../models/hr_models.dart';
import 'hr_demo_data.dart';

abstract class HrDataSource {
  Future<OrgUnit> structure();
  Future<List<BranchLocation>> branches();
  Future<List<HrRecord>> records(HrSection section);
}

class HrApiDataSource implements HrDataSource {
  final ApiClient api;
  HrApiDataSource(this.api);

  @override
  Future<OrgUnit> structure() async =>
      OrgUnitModel.fromJson(asMap(await api.get(Endpoints.orgStructure)));

  @override
  Future<List<BranchLocation>> branches() async =>
      asList(await api.get(Endpoints.branches))
          .map(BranchLocationModel.fromJson)
          .toList();

  @override
  Future<List<HrRecord>> records(HrSection section) async =>
      asList(await api.get(Endpoints.hrRecords(section.apiKey)))
          .map(HrRecordModel.fromJson)
          .toList();
}

class HrDemoDataSource implements HrDataSource {
  final DemoStore store;
  HrDemoDataSource(this.store);

  Future<T> _delay<T>(T v) =>
      Future.delayed(const Duration(milliseconds: 250), () => v);

  @override
  Future<OrgUnit> structure() => _delay(HrDemoData.structure);

  @override
  Future<List<BranchLocation>> branches() => _delay(HrDemoData.branches);

  @override
  Future<List<HrRecord>> records(HrSection section) =>
      _delay(HrDemoData.records(section));
}
