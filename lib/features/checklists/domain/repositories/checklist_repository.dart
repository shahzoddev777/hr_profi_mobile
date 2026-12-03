import '../entities/checklist.dart';

abstract class ChecklistRepository {
  Future<List<Checklist>> mine();
  Future<void> submit(Checklist checklist);
}
