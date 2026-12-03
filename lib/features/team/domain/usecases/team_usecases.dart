import '../../../../core/usecase/usecase.dart';
import '../entities/team.dart';
import '../repositories/team_repository.dart';

class GetTeamSummary implements UseCase<TeamSummary, NoParams> {
  final TeamRepository _repo;
  GetTeamSummary(this._repo);
  @override
  Future<TeamSummary> call(NoParams params) => _repo.summary();
}

class GetTeamMembers implements UseCase<List<TeamMember>, NoParams> {
  final TeamRepository _repo;
  GetTeamMembers(this._repo);
  @override
  Future<List<TeamMember>> call(NoParams params) => _repo.members();
}

class TeamUseCases {
  final GetTeamSummary _summary;
  final GetTeamMembers _members;

  TeamUseCases(TeamRepository repo)
      : _summary = GetTeamSummary(repo),
        _members = GetTeamMembers(repo);

  Future<TeamSummary> summary() => _summary(const NoParams());
  Future<List<TeamMember>> members() => _members(const NoParams());
}
