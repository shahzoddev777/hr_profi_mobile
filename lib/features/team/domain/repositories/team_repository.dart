import '../entities/team.dart';

abstract class TeamRepository {
  Future<TeamSummary> summary();
  Future<List<TeamMember>> members();
}
