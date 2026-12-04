import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/checklist.dart';
import '../models/checklist_model.dart';

abstract class ChecklistDataSource {
  Future<List<Checklist>> mine();
  Future<void> submit(Checklist checklist);
}

class ChecklistApiDataSource implements ChecklistDataSource {
  final ApiClient api;
  ChecklistApiDataSource(this.api);

  @override
  Future<List<Checklist>> mine() async =>
      asList(await api.get(Endpoints.myChecklists))
          .map(ChecklistModel.fromJson)
          .toList();

  @override
  Future<void> submit(Checklist checklist) async {
    await api.post(Endpoints.checklistSubmit(checklist.id), {
      'items': [
        for (final i in checklist.items) {'id': i.id, 'done': i.done}
      ],
    });
    // Demo manba kabi: yuborilgandan keyin "Yuborish" tugmasi yashirinsin.
    checklist.submitted = true;
  }
}

class ChecklistDemoDataSource implements ChecklistDataSource {
  final DemoStore store;
  ChecklistDemoDataSource(this.store);

  @override
  Future<List<Checklist>> mine() => store.myChecklists();

  @override
  Future<void> submit(Checklist checklist) => store.submitChecklist(checklist);
}
