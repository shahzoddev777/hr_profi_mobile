import '../entities/library_doc.dart';

abstract class LibraryRepository {
  Future<List<LibraryDoc>> list();
  Future<LibraryDoc> acknowledge(LibraryDoc doc);
}
