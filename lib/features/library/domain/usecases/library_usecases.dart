import '../../../../core/usecase/usecase.dart';
import '../entities/library_doc.dart';
import '../repositories/library_repository.dart';

class GetLibrary implements UseCase<List<LibraryDoc>, NoParams> {
  final LibraryRepository _repo;
  GetLibrary(this._repo);
  @override
  Future<List<LibraryDoc>> call(NoParams params) => _repo.list();
}

class AcknowledgeDocument implements UseCase<LibraryDoc, LibraryDoc> {
  final LibraryRepository _repo;
  AcknowledgeDocument(this._repo);
  @override
  Future<LibraryDoc> call(LibraryDoc doc) => _repo.acknowledge(doc);
}

class LibraryUseCases {
  final GetLibrary _list;
  final AcknowledgeDocument _acknowledge;

  LibraryUseCases(LibraryRepository repo)
      : _list = GetLibrary(repo),
        _acknowledge = AcknowledgeDocument(repo);

  Future<List<LibraryDoc>> list() => _list(const NoParams());
  Future<LibraryDoc> acknowledge(LibraryDoc doc) => _acknowledge(doc);
}
