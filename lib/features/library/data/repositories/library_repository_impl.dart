import '../../domain/entities/library_doc.dart';
import '../../domain/repositories/library_repository.dart';
import '../datasources/library_data_source.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  final LibraryDataSource _source;
  LibraryRepositoryImpl(this._source);

  @override
  Future<List<LibraryDoc>> list() => _source.list();

  @override
  Future<LibraryDoc> acknowledge(LibraryDoc doc) => _source.acknowledge(doc);
}
