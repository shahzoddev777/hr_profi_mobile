import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/team.dart';
import '../models/team_model.dart';

abstract class TeamDataSource {
  Future<TeamSummary> summary();
  Future<List<TeamMember>> members();
}

class TeamApiDataSource implements TeamDataSource {
  final ApiClient api;
  TeamApiDataSource(this.api);

  @override
  Future<TeamSummary> summary() async =>
      TeamModel.summaryFromJson(asMap(await api.get(Endpoints.teamSummary)));

  @override
  Future<List<TeamMember>> members() async =>
      asList(await api.get(Endpoints.team))
          .map(TeamModel.memberFromJson)
          .toList();
}

class TeamDemoDataSource implements TeamDataSource {
  final DemoStore store;
  TeamDemoDataSource(this.store);

  @override
  Future<TeamSummary> summary() => store.teamSummary();

  @override
  Future<List<TeamMember>> members() => store.team();
}
