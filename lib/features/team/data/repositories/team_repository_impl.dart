import '../../domain/entities/team.dart';
import '../../domain/repositories/team_repository.dart';
import '../datasources/team_data_source.dart';

class TeamRepositoryImpl implements TeamRepository {
  final TeamDataSource _source;
  TeamRepositoryImpl(this._source);

  @override
  Future<TeamSummary> summary() => _source.summary();

  @override
  Future<List<TeamMember>> members() => _source.members();
}
