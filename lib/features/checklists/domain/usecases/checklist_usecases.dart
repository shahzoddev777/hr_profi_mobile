import '../../../../core/usecase/usecase.dart';
import '../entities/checklist.dart';
import '../repositories/checklist_repository.dart';

class GetMyChecklists implements UseCase<List<Checklist>, NoParams> {
  final ChecklistRepository _repo;
  GetMyChecklists(this._repo);
  @override
  Future<List<Checklist>> call(NoParams params) => _repo.mine();
}

class SubmitChecklist implements UseCase<void, Checklist> {
  final ChecklistRepository _repo;
  SubmitChecklist(this._repo);
  @override
  Future<void> call(Checklist checklist) => _repo.submit(checklist);
}

class ChecklistUseCases {
  final GetMyChecklists _mine;
  final SubmitChecklist _submit;

  ChecklistUseCases(ChecklistRepository repo)
      : _mine = GetMyChecklists(repo),
        _submit = SubmitChecklist(repo);

  Future<List<Checklist>> mine() => _mine(const NoParams());
  Future<void> submit(Checklist checklist) => _submit(checklist);
}
