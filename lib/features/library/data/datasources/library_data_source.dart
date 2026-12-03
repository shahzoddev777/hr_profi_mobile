import '../../../../core/network/api_client.dart';
import '../../../../core/network/endpoints.dart';
import '../../../../core/network/response.dart';
import '../../../../data/demo/demo_store.dart';
import '../../domain/entities/library_doc.dart';
import '../models/library_doc_model.dart';

abstract class LibraryDataSource {
  Future<List<LibraryDoc>> list();
  Future<LibraryDoc> acknowledge(LibraryDoc doc);
}

class LibraryApiDataSource implements LibraryDataSource {
  final ApiClient api;
  LibraryApiDataSource(this.api);

  @override
  Future<List<LibraryDoc>> list() async =>
      asList(await api.get(Endpoints.library))
          .map(LibraryDocModel.fromJson)
          .toList();

  @override
  Future<LibraryDoc> acknowledge(LibraryDoc doc) async {
    await api.post(Endpoints.libraryAck(doc.id));
    return doc.ack();
  }
}

class LibraryDemoDataSource implements LibraryDataSource {
  final DemoStore store;
  LibraryDemoDataSource(this.store);

  @override
  Future<List<LibraryDoc>> list() => store.library();

  @override
  Future<LibraryDoc> acknowledge(LibraryDoc doc) => store.acknowledge(doc);
}
