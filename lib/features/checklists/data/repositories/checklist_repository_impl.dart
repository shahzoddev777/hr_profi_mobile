import '../../domain/entities/checklist.dart';
import '../../domain/repositories/checklist_repository.dart';
import '../datasources/checklist_data_source.dart';

class ChecklistRepositoryImpl implements ChecklistRepository {
  final ChecklistDataSource _source;
  ChecklistRepositoryImpl(this._source);

  @override
  Future<List<Checklist>> mine() => _source.mine();

  @override
  Future<void> submit(Checklist checklist) => _source.submit(checklist);
}
